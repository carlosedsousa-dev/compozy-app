import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:compozy_app/core/i18n/app_strings.dart';
import 'package:compozy_app/core/presentation/workspace_catalog.dart';
import 'package:compozy_app/core/settings/settings.dart';
import 'package:compozy_app/core/settings/settings_repository.dart';
import 'package:compozy_app/core/theme/compozy_theme.dart';
import 'package:compozy_app/features/agents/data/agents_repository_provider.dart';
import 'package:compozy_app/features/automations/data/automation_repository_impl.dart';
import 'package:compozy_app/features/connection/presentation/connection_banner.dart';
import 'package:compozy_app/features/connection/presentation/connection_status_modal.dart';
import 'package:compozy_app/features/connection/presentation/daemon_setup_screen.dart';
import 'package:compozy_app/features/loops/data/loop_repository_impl.dart';
import 'package:compozy_app/features/sessions/data/session_repository_impl.dart';
import 'package:compozy_app/main.dart';

class _InMemorySettingsRepository implements SettingsRepository {
  Settings _settings;

  _InMemorySettingsRepository([Settings? initial]) : _settings = initial ?? const Settings();

  @override
  Settings? get cachedSettings => _settings;

  @override
  Future<Settings> loadSettings() async => _settings;

  @override
  Future<Settings> getSettings() async => _settings;

  @override
  Future<void> saveSettings(Settings settings) async {
    _settings = settings;
  }

  @override
  Future<void> updateSettings(Settings settings) async {
    _settings = settings;
  }
}

List<Override> _shellOverrides(_InMemorySettingsRepository repository) {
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
    settingsRepositoryProvider.overrideWithValue(repository),
    settingsProvider.overrideWith((ref) => SettingsNotifier(repository)),
  ];
}

Future<void> _pumpApp(
  WidgetTester tester,
  Settings settings, {
  List<Locale> platformLocales = const [Locale('en', 'US')],
}) async {
  tester.view.physicalSize = const Size(400, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  tester.platformDispatcher.localesTestValue = platformLocales;
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);

  final repository = _InMemorySettingsRepository(
    settings.copyWith(hasConfirmedConnection: true, hasSeenOnboarding: true),
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: _shellOverrides(repository),
      child: const MyApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('app locale wiring', () {
    testWidgets('manual pt override renders Portuguese shell labels', (tester) async {
      await _pumpApp(tester, const Settings(languageCode: 'pt'));

      expect(find.text('Sessões'), findsOneWidget);
      expect(find.text('Agentes'), findsOneWidget);
      expect(find.text('Automações'), findsOneWidget);
      expect(find.text('Sessions'), findsNothing);
    });

    testWidgets('manual en override keeps English even on a pt device', (tester) async {
      await _pumpApp(
        tester,
        const Settings(languageCode: 'en'),
        platformLocales: const [Locale('pt', 'PT')],
      );

      expect(find.text('Sessions'), findsOneWidget);
      expect(find.text('Sessões'), findsNothing);
    });

    testWidgets('system pt_PT follows pt-BR when no override is stored', (tester) async {
      await _pumpApp(
        tester,
        const Settings(),
        platformLocales: const [Locale('pt', 'PT')],
      );

      expect(find.text('Sessões'), findsOneWidget);
      expect(find.text('Agentes'), findsOneWidget);
    });

    testWidgets('system en_US falls back to English when no override is stored', (tester) async {
      await _pumpApp(
        tester,
        const Settings(),
        platformLocales: const [Locale('en', 'US')],
      );

      expect(find.text('Sessions'), findsOneWidget);
      expect(find.text('Sessões'), findsNothing);
    });

    testWidgets('system es_ES falls back to English', (tester) async {
      await _pumpApp(
        tester,
        const Settings(),
        platformLocales: const [Locale('es', 'ES')],
      );

      expect(find.text('Sessions'), findsOneWidget);
    });
  });

  group('localized surfaces', () {
    testWidgets('daemon setup screen is fully Portuguese under pt-BR', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: CompozyTheme.darkTheme,
            locale: const Locale('pt', 'BR'),
            supportedLocales: supportedAppLocales,
            localizationsDelegates: const [
              ...GlobalMaterialLocalizations.delegates,
              AppStrings.delegate,
            ],
            home: const DaemonSetupScreen(isAndroid: true),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Conecte ao daemon'), findsOneWidget);
      expect(find.text('Endereço do daemon'), findsOneWidget);
      expect(find.text('Testar conexão'), findsOneWidget);
      expect(find.text('Endereço mostrado no CompozyOS'), findsOneWidget);
      expect(find.text('Continuar offline'), findsNothing);
      expect(find.textContaining('No Android'), findsNothing);
      expect(find.text('Connect to the daemon'), findsNothing);
    });

    testWidgets('connection modal is Portuguese under pt-BR', (tester) async {
      final repository = _InMemorySettingsRepository();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            settingsRepositoryProvider.overrideWithValue(repository),
            settingsProvider.overrideWith((ref) => SettingsNotifier(repository)),
            connectionReportProvider.overrideWith(
              (ref) async => const ConnectionReport.online(),
            ),
            workspaceCatalogProvider.overrideWith((ref) async => const []),
          ],
          child: MaterialApp(
            theme: CompozyTheme.darkTheme,
            locale: const Locale('pt', 'BR'),
            supportedLocales: supportedAppLocales,
            localizationsDelegates: const [
              ...GlobalMaterialLocalizations.delegates,
              AppStrings.delegate,
            ],
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: TextButton(
                    key: const Key('open_connection_modal'),
                    onPressed: () => showConnectionStatusModal(context),
                    child: const Text('open'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('open_connection_modal')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('connection_modal')), findsOneWidget);
      expect(find.text('Conexão com o daemon'), findsOneWidget);
      expect(find.text('URL base'), findsOneWidget);
      expect(find.text('Desconectar'), findsOneWidget);
      expect(find.text('Tentar novamente'), findsOneWidget);
      expect(find.text('Daemon connection'), findsNothing);
    });
  });

  group('language preference persistence', () {
    test('override persists across restarts without touching stored keys', () async {
      SharedPreferences.setMockInitialValues({
        'compozy_base_url': 'http://192.168.0.10:2123',
        'compozy_theme_mode': 'light',
        'compozy_confirmed_connection': true,
      });
      final prefs = await SharedPreferences.getInstance();

      final repository = SettingsRepository(preferences: prefs);
      final loaded = await repository.loadSettings();
      await repository.saveSettings(
        loaded.copyWith(languageCode: 'pt', hasSeenOnboarding: true),
      );

      final restarted = SettingsRepository(preferences: prefs);
      final reloaded = await restarted.loadSettings();

      expect(reloaded.languageCode, 'pt');
      expect(reloaded.hasSeenOnboarding, isTrue);
      expect(reloaded.baseUrl, 'http://192.168.0.10:2123');
      expect(reloaded.themeMode, ThemeMode.light);
      expect(reloaded.hasConfirmedConnection, isTrue);
      expect(
        prefs.getString('compozy_language_code'),
        'pt',
        reason: 'the override uses its own new key',
      );
    });

    test('clearing the override restores system-follow and removes the key', () async {
      final prefs = await SharedPreferences.getInstance();
      final repository = SettingsRepository(preferences: prefs);

      await repository.saveSettings(const Settings(languageCode: 'pt'));
      expect((await repository.loadSettings()).languageCode, 'pt');

      final withOverride = await repository.loadSettings();
      await repository.saveSettings(withOverride.copyWith(clearLanguageCode: true));

      final restarted = SettingsRepository(preferences: prefs);
      final reloaded = await restarted.loadSettings();

      expect(reloaded.languageCode, isNull);
      expect(prefs.getString('compozy_language_code'), isNull);
    });

    test('unsupported stored codes are ignored (system follow)', () async {
      SharedPreferences.setMockInitialValues({'compozy_language_code': 'de'});
      final prefs = await SharedPreferences.getInstance();

      final loaded = await SettingsRepository(preferences: prefs).loadSettings();

      expect(loaded.languageCode, isNull);
    });
  });
}
