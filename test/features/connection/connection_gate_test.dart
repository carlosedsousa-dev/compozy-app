import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:compozy_app/core/presentation/app_shell.dart';
import 'package:compozy_app/core/presentation/workspace_catalog.dart';
import 'package:compozy_app/core/settings/settings.dart';
import 'package:compozy_app/core/settings/settings_repository.dart';
import 'package:compozy_app/features/agents/data/agents_repository_provider.dart';
import 'package:compozy_app/features/automations/data/automation_repository_impl.dart';
import 'package:compozy_app/features/connection/presentation/connection_banner.dart';
import 'package:compozy_app/features/connection/presentation/connection_gate.dart';
import 'package:compozy_app/features/connection/presentation/daemon_setup_screen.dart';
import 'package:compozy_app/features/loops/data/loop_repository_impl.dart';
import 'package:compozy_app/features/sessions/data/session_repository_impl.dart';

List<Override> _shellOverrides() {
  return [
    sessionsProvider.overrideWith((ref) => Future.value(const [])),
    loopsProvider.overrideWith((ref) => Future.value(const [])),
    agentsPresenceProvider.overrideWith((ref) => Future.value(const [])),
    automationJobsProvider.overrideWith((ref) => Future.value(const [])),
    automationTriggersProvider.overrideWith((ref) => Future.value(const [])),
    automationSchedulerProvider.overrideWith(
      (ref) => Future.value(const SchedulerStatus()),
    ),
    workspaceCatalogProvider.overrideWith(
      (ref) async => const [
        WorkspaceSummary(id: 'ws_test', name: 'Test Workspace'),
      ],
    ),
    connectionReportProvider.overrideWith(
      (ref) async => const ConnectionReport.online(),
    ),
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('ConnectionGate State Matrix', () {
    testWidgets('1. Confirmed -> Shell immediately without setup or waiting', (tester) async {
      SharedPreferences.setMockInitialValues({
        'compozy_confirmed_connection': true,
      });
      final prefs = await SharedPreferences.getInstance();
      final repository = SettingsRepository(preferences: prefs);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            settingsRepositoryProvider.overrideWithValue(repository),
            ..._shellOverrides(),
          ],
          child: const MaterialApp(
            home: ConnectionGate(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(AppNavigationShell), findsOneWidget);
      expect(find.byType(DaemonSetupScreen), findsNothing);
    });

    testWidgets('2. Unconfirmed -> DaemonSetupScreen on every platform', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final repository = SettingsRepository(preferences: prefs);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            settingsRepositoryProvider.overrideWithValue(repository),
            ..._shellOverrides(),
            settingsProvider.overrideWith(
              (ref) => SettingsNotifier(
                repository,
                const Settings(hasConfirmedConnection: false),
              ),
            ),
          ],
          child: const MaterialApp(
            home: ConnectionGate(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(DaemonSetupScreen), findsOneWidget);
      expect(find.byType(AppNavigationShell), findsNothing);
      expect(find.text('Connect to the daemon'), findsOneWidget);
    });

    testWidgets('3. No offline escape: a failed attempt never reaches the shell',
        (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final repository = SettingsRepository(preferences: prefs);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            settingsRepositoryProvider.overrideWithValue(repository),
            ..._shellOverrides(),
            settingsProvider.overrideWith(
              (ref) => SettingsNotifier(
                repository,
                const Settings(hasConfirmedConnection: false),
              ),
            ),
          ],
          child: MaterialApp(
            home: ConnectionGate(
              testConnectionOverride: (url) async => null,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(DaemonSetupScreen), findsOneWidget);
      expect(find.byType(AppNavigationShell), findsNothing);
      // There is no bypass control of any kind.
      expect(find.byKey(const Key('daemon_setup_offline_button')), findsNothing);
      expect(find.text('Continue offline'), findsNothing);

      await tester.enterText(
        find.byKey(const Key('daemon_setup_url_field')),
        'https://daemon.example:8443',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('daemon_setup_test_button')));
      await tester.pumpAndSettle();

      // Still on the form, with the error visible.
      expect(find.byType(DaemonSetupScreen), findsOneWidget);
      expect(find.byKey(const Key('daemon_setup_error_banner')), findsOneWidget);
      expect(find.byType(AppNavigationShell), findsNothing);

      final savedSettings = await repository.loadSettings();
      expect(savedSettings.hasConfirmedConnection, isFalse);
    });

    testWidgets('4. Setup success persists confirmation and lands in shell', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final repository = SettingsRepository(preferences: prefs);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            settingsRepositoryProvider.overrideWithValue(repository),
            ..._shellOverrides(),
            settingsProvider.overrideWith(
              (ref) => SettingsNotifier(
                repository,
                const Settings(
                  baseUrl: 'http://192.168.0.10:2123',
                  hasConfirmedConnection: false,
                ),
              ),
            ),
          ],
          child: MaterialApp(
            home: ConnectionGate(
              testConnectionOverride: (url) async {
                return {
                  'info': {
                    'title': 'CompozyOS Daemon',
                    'version': '1.0.0',
                  },
                };
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(DaemonSetupScreen), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('daemon_setup_url_field')),
        'http://192.168.0.10:2123',
      );
      await tester.pumpAndSettle();

      // Tap Test connection
      final testBtnFinder = find.byKey(const Key('daemon_setup_test_button'));
      await tester.ensureVisible(testBtnFinder);
      await tester.tap(testBtnFinder);
      await tester.pumpAndSettle();

      // Verify connected banner appears
      expect(find.byKey(const Key('daemon_setup_success_banner')), findsOneWidget);

      // Tap Continue
      final continueBtnFinder = find.byKey(const Key('daemon_setup_continue_button'));
      await tester.ensureVisible(continueBtnFinder);
      await tester.tap(continueBtnFinder);
      await tester.pumpAndSettle();

      // Now lands in shell
      expect(find.byType(AppNavigationShell), findsOneWidget);
      expect(find.byType(DaemonSetupScreen), findsNothing);

      // Confirmed connection persisted in settings
      final savedSettings = await repository.loadSettings();
      expect(savedSettings.hasConfirmedConnection, isTrue);
    });

    testWidgets('5. Disconnect clears confirmation and returns to setup',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        'compozy_confirmed_connection': true,
      });
      final prefs = await SharedPreferences.getInstance();
      final repository = SettingsRepository(preferences: prefs);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            settingsRepositoryProvider.overrideWithValue(repository),
            ..._shellOverrides(),
          ],
          child: const MaterialApp(
            home: ConnectionGate(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppNavigationShell), findsOneWidget);

      await tester.tap(find.byKey(const Key('app_connection_pill')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('connection_modal')), findsOneWidget);

      await tester.tap(find.byKey(const Key('connection_modal_disconnect')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('connection_disconnect_confirm')));
      await tester.pumpAndSettle();

      expect(find.byType(DaemonSetupScreen), findsOneWidget);
      expect(find.byType(AppNavigationShell), findsNothing);
      final savedSettings = await repository.loadSettings();
      expect(savedSettings.hasConfirmedConnection, isFalse);
    });
  });
}
