import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:compozy_app/core/network/health_checker.dart';
import 'package:compozy_app/core/presentation/workspace_catalog.dart';
import 'package:compozy_app/core/settings/settings.dart';
import 'package:compozy_app/core/settings/settings_repository.dart';
import 'package:compozy_app/core/theme/compozy_theme.dart';
import 'package:compozy_app/features/connection/presentation/connection_banner.dart';
import 'package:compozy_app/features/settings/presentation/settings_screen.dart';

class _FakeHealthChecker extends HealthChecker {
  final bool healthy;

  _FakeHealthChecker({required this.healthy})
    : super(baseUrl: 'http://localhost:2123');

  @override
  Future<bool> checkHealth() async => healthy;
}

class _InMemorySettingsRepository implements SettingsRepository {
  Settings _settings;

  _InMemorySettingsRepository([Settings? initial])
    : _settings = initial ?? const Settings();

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

Widget _host(
  _InMemorySettingsRepository repository, {
  bool? isAndroid,
  List<Override> overrides = const [],
  ThemeData? theme,
}) {
  return ProviderScope(
    overrides: [
      settingsRepositoryProvider.overrideWithValue(repository),
      settingsProvider.overrideWith((ref) => SettingsNotifier(repository)),
      connectionStatusProvider.overrideWith((ref) => Future.value(true)),
      workspaceCatalogProvider.overrideWith((ref) async => const []),
      ...overrides,
    ],
    child: MaterialApp(
      theme: theme ?? CompozyTheme.darkTheme,
      home: SettingsScreen(isAndroid: isAndroid),
    ),
  );
}

Future<void> _openCategory(WidgetTester tester, String id) async {
  final finder = find.byKey(Key('settings_category_$id'));
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void _usePhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  group('testSettingsScreen (IT-005)', () {
    testWidgets('index lists the categories before any control is shown', (
      tester,
    ) async {
      _usePhoneViewport(tester);
      final repo = _InMemorySettingsRepository(
        const Settings(
          baseUrl: 'http://localhost:2123',
          apiToken: 'initial-token',
          activeWorkspaceId: 'ws-main',
        ),
      );

      await tester.pumpWidget(_host(repo));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('settings_screen')), findsOneWidget);
      expect(
        find.text(
          'Daemon, appearance, language, onboarding and app information.',
        ),
        findsOneWidget,
      );

      for (final id in [
        'daemon',
        'appearance',
        'language',
        'onboarding',
        'about',
      ]) {
        expect(find.byKey(Key('settings_category_$id')), findsOneWidget);
      }

      expect(find.text('Daemon'), findsOneWidget);
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('Language'), findsOneWidget);
      expect(find.text('Onboarding'), findsOneWidget);
      expect(find.text('About'), findsOneWidget);

      // Truthful current values, never fabricated.
      expect(find.text('localhost'), findsOneWidget);
      expect(find.text('Dark'), findsOneWidget);
      expect(find.text('System'), findsOneWidget);
      expect(find.text('v0.2.0'), findsOneWidget);

      // Controls live on the subpage, not on the index.
      expect(find.byKey(const Key('settings_base_url_field')), findsNothing);
      expect(find.byKey(const Key('settings_save_button')), findsNothing);
    });

    testWidgets('daemon subpage renders input fields and action buttons', (
      tester,
    ) async {
      _usePhoneViewport(tester);
      final repo = _InMemorySettingsRepository(
        const Settings(
          baseUrl: 'http://localhost:2123',
          apiToken: 'initial-token',
          activeWorkspaceId: 'ws-main',
        ),
      );

      await tester.pumpWidget(_host(repo));
      await tester.pumpAndSettle();
      await _openCategory(tester, 'daemon');

      expect(
        find.byKey(const Key('settings_subpage_back_button')),
        findsOneWidget,
      );

      // Input fields
      expect(find.byKey(const Key('settings_base_url_field')), findsOneWidget);
      expect(find.byKey(const Key('settings_api_token_field')), findsOneWidget);
      expect(find.byKey(const Key('settings_workspace_field')), findsOneWidget);

      // Verify prefilled values
      expect(find.text('http://localhost:2123'), findsOneWidget);
      expect(find.text('initial-token'), findsOneWidget);
      expect(find.text('ws-main'), findsWidgets);

      // Action buttons
      expect(
        find.byKey(const Key('settings_test_connection_button')),
        findsOneWidget,
      );
      expect(find.text('Test connection'), findsOneWidget);
      expect(find.byKey(const Key('settings_save_button')), findsOneWidget);
      expect(find.text('Save changes'), findsOneWidget);
      expect(find.byKey(const Key('settings_reset_button')), findsOneWidget);
      expect(find.text('Reset to defaults'), findsOneWidget);
    });

    testWidgets('displays inline error text when invalid Base URL is entered', (
      tester,
    ) async {
      _usePhoneViewport(tester);
      final repo = _InMemorySettingsRepository(
        const Settings(baseUrl: 'http://localhost:2123'),
      );

      await tester.pumpWidget(_host(repo));
      await tester.pumpAndSettle();
      await _openCategory(tester, 'daemon');

      final baseUrlField = find.byKey(const Key('settings_base_url_field'));

      // Enter invalid URL with a non-http scheme
      await tester.enterText(baseUrlField, 'ftp://');
      await tester.pumpAndSettle();

      expect(
        find.text('The URL scheme must be http:// or https://'),
        findsOneWidget,
      );

      // Enter completely malformed string
      await tester.enterText(baseUrlField, 'not a valid url');
      await tester.pumpAndSettle();

      expect(
        find.text('Enter a valid URL with scheme (e.g. http://localhost:2123)'),
        findsOneWidget,
      );

      // Empty field
      await tester.enterText(baseUrlField, '   ');
      await tester.pumpAndSettle();

      expect(find.text('Base URL is required'), findsOneWidget);
    });

    testWidgets(
      'toggles API token visibility when visibility icon is pressed',
      (tester) async {
        _usePhoneViewport(tester);
        final repo = _InMemorySettingsRepository(
          const Settings(apiToken: 'secret-auth-token'),
        );

        await tester.pumpWidget(_host(repo));
        await tester.pumpAndSettle();
        await _openCategory(tester, 'daemon');

        // Initially obscureText is true
        final tokenFieldFinder = find.byKey(
          const Key('settings_api_token_field'),
        );
        expect(tokenFieldFinder, findsOneWidget);
        final editableTextInitial = tester.widget<EditableText>(
          find.descendant(
            of: tokenFieldFinder,
            matching: find.byType(EditableText),
          ),
        );
        expect(editableTextInitial.obscureText, isTrue);

        // Tap toggle visibility button
        await tester.tap(
          find.byKey(const Key('settings_toggle_token_visibility')),
        );
        await tester.pumpAndSettle();

        final editableTextRevealed = tester.widget<EditableText>(
          find.descendant(
            of: tokenFieldFinder,
            matching: find.byType(EditableText),
          ),
        );
        expect(editableTextRevealed.obscureText, isFalse);
      },
    );

    testWidgets('tests connection successfully and displays success feedback', (
      tester,
    ) async {
      _usePhoneViewport(tester);
      final repo = _InMemorySettingsRepository();

      await tester.pumpWidget(
        _host(
          repo,
          overrides: [
            healthCheckerProvider.overrideWithValue(
              _FakeHealthChecker(healthy: true),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      await _openCategory(tester, 'daemon');

      await tester.tap(
        find.byKey(const Key('settings_test_connection_button')),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('connection_test_success_banner')),
        findsOneWidget,
      );
      expect(find.text('Daemon is reachable (HTTP 200 OK)'), findsWidgets);
    });

    testWidgets('tests connection failure and displays error feedback', (
      tester,
    ) async {
      _usePhoneViewport(tester);
      final repo = _InMemorySettingsRepository();

      await tester.pumpWidget(
        _host(
          repo,
          overrides: [
            healthCheckerProvider.overrideWithValue(
              _FakeHealthChecker(healthy: false),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      await _openCategory(tester, 'daemon');

      await tester.tap(
        find.byKey(const Key('settings_test_connection_button')),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('connection_test_error_banner')),
        findsOneWidget,
      );
      expect(
        find.text('Connection failed: unable to reach the daemon'),
        findsWidgets,
      );
    });

    testWidgets(
      'saves updated settings with confirmation when changing host, and displays snackbar',
      (tester) async {
        _usePhoneViewport(tester);
        final repo = _InMemorySettingsRepository();
        late SettingsNotifier notifier;

        await tester.pumpWidget(
          _host(
            repo,
            overrides: [
              settingsProvider.overrideWith((ref) {
                notifier = SettingsNotifier(repo);
                return notifier;
              }),
            ],
          ),
        );
        await tester.pumpAndSettle();
        await _openCategory(tester, 'daemon');

        // Enter new Base URL pointing to a remote host
        final baseUrlField = find.byKey(const Key('settings_base_url_field'));
        await tester.enterText(baseUrlField, 'http://192.168.1.100:2123');

        // Enter new API Token
        final tokenField = find.byKey(const Key('settings_api_token_field'));
        await tester.enterText(tokenField, 'secure_bearer_token_999');

        // Enter new Workspace
        final workspaceField = find.byKey(
          const Key('settings_workspace_field'),
        );
        await tester.enterText(workspaceField, 'ws_production_backend');

        await tester.pump();

        // Tap Save changes
        final saveButtonFinder = find.byKey(const Key('settings_save_button'));
        await tester.ensureVisible(saveButtonFinder);
        await tester.pumpAndSettle();
        await tester.tap(saveButtonFinder);
        await tester.pumpAndSettle();

        // Confirmation dialog should appear because host changed to an external host
        expect(
          find.byKey(const Key('confirm_url_change_dialog')),
          findsOneWidget,
        );
        expect(find.text('Change daemon URL?'), findsOneWidget);

        // Tap Confirm
        await tester.tap(find.byKey(const Key('confirm_url_change_button')));
        await tester.pumpAndSettle();

        // Verify state was saved to provider
        expect(notifier.state.baseUrl, 'http://192.168.1.100:2123');
        expect(notifier.state.apiToken, 'secure_bearer_token_999');
        expect(notifier.state.activeWorkspaceId, 'ws_production_backend');

        // Verify snackbar is displayed
        expect(find.text('Settings saved'), findsOneWidget);
      },
    );

    testWidgets(
      'cancels destructive reset defaults when safe default is chosen',
      (tester) async {
        _usePhoneViewport(tester);
        final repo = _InMemorySettingsRepository(
          const Settings(
            baseUrl: 'http://custom-host:9999',
            apiToken: 'custom-token',
            activeWorkspaceId: 'custom-ws',
          ),
        );
        late SettingsNotifier notifier;

        await tester.pumpWidget(
          _host(
            repo,
            overrides: [
              settingsProvider.overrideWith((ref) {
                notifier = SettingsNotifier(repo);
                return notifier;
              }),
            ],
          ),
        );
        await tester.pumpAndSettle();
        await _openCategory(tester, 'daemon');

        final resetButtonFinder = find.byKey(
          const Key('settings_reset_button'),
        );
        await tester.ensureVisible(resetButtonFinder);
        await tester.pumpAndSettle();
        await tester.tap(resetButtonFinder);
        await tester.pumpAndSettle();

        // Confirmation dialog must appear
        expect(
          find.byKey(const Key('confirm_reset_defaults_dialog')),
          findsOneWidget,
        );
        expect(find.text('Reset settings to defaults?'), findsOneWidget);

        // Tap Cancel (safe default)
        await tester.tap(find.byKey(const Key('cancel_reset_defaults_button')));
        await tester.pumpAndSettle();

        // Verify settings were NOT reset
        expect(notifier.state.baseUrl, 'http://custom-host:9999');
        expect(notifier.state.apiToken, 'custom-token');
        expect(find.text('http://custom-host:9999'), findsOneWidget);
      },
    );

    testWidgets('confirms destructive reset defaults with danger action', (
      tester,
    ) async {
      _usePhoneViewport(tester);
      final repo = _InMemorySettingsRepository(
        const Settings(
          baseUrl: 'http://custom-host:9999',
          apiToken: 'custom-token',
          activeWorkspaceId: 'custom-ws',
          themeMode: ThemeMode.light,
          languageCode: 'en',
        ),
      );
      late SettingsNotifier notifier;

      await tester.pumpWidget(
        _host(
          repo,
          theme: CompozyTheme.lightTheme,
          overrides: [
            settingsProvider.overrideWith((ref) {
              notifier = SettingsNotifier(repo);
              return notifier;
            }),
          ],
        ),
      );
      await tester.pumpAndSettle();
      await _openCategory(tester, 'daemon');

      final resetButtonFinder = find.byKey(const Key('settings_reset_button'));
      await tester.ensureVisible(resetButtonFinder);
      await tester.pumpAndSettle();
      await tester.tap(resetButtonFinder);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('confirm_reset_defaults_dialog')),
        findsOneWidget,
      );

      // Tap Confirm Reset (danger action)
      await tester.tap(find.byKey(const Key('confirm_reset_defaults_button')));
      await tester.pumpAndSettle();

      // Verify daemon defaults restored
      expect(notifier.state.baseUrl, 'http://localhost:2123');
      expect(notifier.state.apiToken, isNull);
      expect(notifier.state.activeWorkspaceId, isNull);
      // Appearance and language are separate categories and stay untouched.
      expect(notifier.state.themeMode, ThemeMode.light);
      expect(notifier.state.languageCode, 'en');

      expect(find.text('http://localhost:2123'), findsOneWidget);
      expect(find.text('Settings reset to defaults'), findsOneWidget);
    });

    testWidgets(
      'shows loopback helper on Android with effective URL, and disappears on non-loopback',
      (tester) async {
        _usePhoneViewport(tester);
        final repo = _InMemorySettingsRepository(
          const Settings(baseUrl: 'http://localhost:2123'),
        );

        await tester.pumpWidget(_host(repo, isAndroid: true));
        await tester.pumpAndSettle();
        await _openCategory(tester, 'daemon');

        // Loopback helper is visible on Android with localhost
        expect(
          find.byKey(const Key('settings_loopback_helper')),
          findsOneWidget,
        );
        expect(
          find.textContaining('localhost refers to the device itself'),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('settings_effective_url_text')),
          findsOneWidget,
        );
        expect(find.text('http://10.0.2.2:2123'), findsOneWidget);

        // Enter non-loopback custom IP
        final baseUrlField = find.byKey(const Key('settings_base_url_field'));
        await tester.enterText(baseUrlField, 'http://192.168.1.120:2123');
        await tester.pumpAndSettle();

        // Loopback helper should disappear
        expect(find.byKey(const Key('settings_loopback_helper')), findsNothing);

        // Enter emulator gateway 10.0.2.2 (already the phone-to-host gateway)
        await tester.enterText(baseUrlField, 'http://10.0.2.2:2123');
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('settings_loopback_helper')), findsNothing);

        // Enter 127.0.0.1 (loopback) again
        await tester.enterText(baseUrlField, 'http://127.0.0.1:8080');
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('settings_loopback_helper')),
          findsOneWidget,
        );
        expect(find.text('http://10.0.2.2:8080'), findsOneWidget);
      },
    );

    testWidgets('does not show loopback helper when not running on Android', (
      tester,
    ) async {
      _usePhoneViewport(tester);
      final repo = _InMemorySettingsRepository(
        const Settings(baseUrl: 'http://localhost:2123'),
      );

      await tester.pumpWidget(_host(repo, isAndroid: false));
      await tester.pumpAndSettle();
      await _openCategory(tester, 'daemon');

      expect(find.byKey(const Key('settings_loopback_helper')), findsNothing);
    });

    testWidgets('test connection works on Android with custom checker', (
      tester,
    ) async {
      _usePhoneViewport(tester);
      final repo = _InMemorySettingsRepository(
        const Settings(baseUrl: 'http://localhost:2123'),
      );

      await tester.pumpWidget(
        _host(
          repo,
          isAndroid: true,
          overrides: [
            healthCheckerProvider.overrideWithValue(
              _FakeHealthChecker(healthy: true),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      await _openCategory(tester, 'daemon');

      await tester.tap(
        find.byKey(const Key('settings_test_connection_button')),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('connection_test_success_banner')),
        findsOneWidget,
      );
      expect(find.text('Daemon is reachable (HTTP 200 OK)'), findsWidgets);
    });

    testWidgets('about subpage shows app version and beta stage', (
      tester,
    ) async {
      _usePhoneViewport(tester);
      final repo = _InMemorySettingsRepository();

      await tester.pumpWidget(_host(repo));
      await tester.pumpAndSettle();
      await _openCategory(tester, 'about');

      final aboutFinder = find.byKey(const Key('settings_about_version'));
      expect(aboutFinder, findsOneWidget);
      final aboutText = tester.widget<Text>(aboutFinder).data;
      expect(aboutText, contains('v0.2.0'));
      expect(aboutText, contains('beta'));
    });
  });
}
