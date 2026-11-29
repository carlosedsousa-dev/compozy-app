import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:compozy_app/core/i18n/app_strings.dart';
import 'package:compozy_app/core/settings/settings.dart';
import 'package:compozy_app/core/settings/settings_repository.dart';
import 'package:compozy_app/core/theme/compozy_theme.dart';
import 'package:compozy_app/features/connection/presentation/daemon_setup_screen.dart';

class _InMemorySettingsRepository implements SettingsRepository {
  Settings _settings;

  _InMemorySettingsRepository(Settings initial) : _settings = initial;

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

const List<String> _forbiddenWords = <String>[
  'localhost',
  '10.0.2.2',
  '127.0.0.1',
  'emulator',
  'emulador',
];

void _expectNoForbiddenCopy(WidgetTester tester) {
  final texts = tester
      .widgetList<Text>(find.byType(Text))
      .map((text) => text.data ?? text.textSpan?.toPlainText() ?? '');
  for (final text in texts) {
    final lowered = text.toLowerCase();
    for (final word in _forbiddenWords) {
      expect(
        lowered.contains(word),
        isFalse,
        reason: 'Rendered copy must not mention "$word" (found: "$text")',
      );
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('DaemonSetupScreen', () {
    testWidgets('a fresh install starts with an empty, neutral address field',
        (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: DaemonSetupScreen(isAndroid: true),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final urlFieldFinder = find.byKey(const Key('daemon_setup_url_field'));
      expect(urlFieldFinder, findsOneWidget);
      expect(
        tester.widget<TextFormField>(urlFieldFinder).controller?.text,
        isEmpty,
      );

      // The hint names where the address comes from instead of showing a
      // local address.
      expect(find.text('Address shown in CompozyOS'), findsOneWidget);
      _expectNoForbiddenCopy(tester);
    });

    testWidgets('a previously saved address is restored for a reconnect',
        (tester) async {
      final repository = _InMemorySettingsRepository(
        const Settings(baseUrl: 'http://192.168.0.10:2123'),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            settingsRepositoryProvider.overrideWithValue(repository),
            settingsProvider.overrideWith((ref) => SettingsNotifier(repository)),
          ],
          child: const MaterialApp(home: DaemonSetupScreen()),
        ),
      );
      await tester.pumpAndSettle();

      final urlField = find.byKey(const Key('daemon_setup_url_field'));
      expect(
        tester.widget<TextFormField>(urlField).controller?.text,
        'http://192.168.0.10:2123',
      );
    });

    testWidgets(
        'successful test shows connected status and persists address + confirmation',
        (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final repository = SettingsRepository(preferences: prefs);

      bool connectedCallbackCalled = false;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            settingsRepositoryProvider.overrideWithValue(repository),
            settingsProvider.overrideWith(
              (ref) => SettingsNotifier(
                repository,
                const Settings(hasConfirmedConnection: false),
              ),
            ),
          ],
          child: MaterialApp(
            home: DaemonSetupScreen(
              onConnected: () {
                connectedCallbackCalled = true;
              },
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

      final urlField = find.byKey(const Key('daemon_setup_url_field'));
      await tester.enterText(urlField, 'https://daemon.example:8443');
      await tester.pumpAndSettle();

      final testBtnFinder = find.byKey(const Key('daemon_setup_test_button'));
      await tester.ensureVisible(testBtnFinder);
      await tester.tap(testBtnFinder);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('daemon_setup_success_banner')), findsOneWidget);
      expect(find.text('Connected'), findsOneWidget);
      expect(find.text('CompozyOS Daemon · v1.0.0'), findsOneWidget);

      final continueBtnFinder =
          find.byKey(const Key('daemon_setup_continue_button'));
      expect(continueBtnFinder, findsOneWidget);

      await tester.ensureVisible(continueBtnFinder);
      await tester.tap(continueBtnFinder);
      await tester.pumpAndSettle();

      expect(connectedCallbackCalled, isTrue);

      final savedSettings = await repository.loadSettings();
      expect(savedSettings.baseUrl, equals('https://daemon.example:8443'));
      expect(savedSettings.hasConfirmedConnection, isTrue);
    });

    testWidgets(
        'a failed connection stays on the form with the error and no shell',
        (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final repository = SettingsRepository(preferences: prefs);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            settingsRepositoryProvider.overrideWithValue(repository),
            settingsProvider.overrideWith(
              (ref) => SettingsNotifier(
                repository,
                const Settings(hasConfirmedConnection: false),
              ),
            ),
          ],
          child: MaterialApp(
            home: DaemonSetupScreen(
              testConnectionOverride: (url) async {
                return null; // Simulates connection failure
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('daemon_setup_url_field')),
        'https://daemon.example:8443',
      );
      await tester.pumpAndSettle();

      final testBtnFinder = find.byKey(const Key('daemon_setup_test_button'));
      await tester.ensureVisible(testBtnFinder);
      await tester.tap(testBtnFinder);
      await tester.pumpAndSettle();

      // The user stays on the form, with the reason shown.
      expect(find.byKey(const Key('daemon_setup_url_field')), findsOneWidget);
      expect(find.byKey(const Key('daemon_setup_error_banner')), findsOneWidget);
      expect(find.text('Connection failed'), findsOneWidget);

      // Retry is still the primary action: no shell, no continue.
      expect(find.byKey(const Key('daemon_setup_test_button')), findsOneWidget);
      expect(find.byKey(const Key('daemon_setup_continue_button')), findsNothing);

      final savedSettings = await repository.loadSettings();
      expect(savedSettings.hasConfirmedConnection, isFalse);
    });

    testWidgets('offers no offline escape from the connection form',
        (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: DaemonSetupScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('daemon_setup_offline_button')), findsNothing);
      expect(find.text('Continue offline'), findsNothing);
      expect(find.text('Continuar offline'), findsNothing);
    });

    testWidgets('inline URL validation rejects invalid scheme or empty host',
        (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: DaemonSetupScreen()),
        ),
      );
      await tester.pumpAndSettle();

      final urlField = find.byKey(const Key('daemon_setup_url_field'));
      final testBtnFinder = find.byKey(const Key('daemon_setup_test_button'));

      await tester.enterText(urlField, 'ftp://invalid-url');
      await tester.ensureVisible(testBtnFinder);
      await tester.tap(testBtnFinder);
      await tester.pumpAndSettle();

      expect(find.text('Scheme must be http or https'), findsOneWidget);

      await tester.enterText(urlField, '');
      await tester.ensureVisible(testBtnFinder);
      await tester.tap(testBtnFinder);
      await tester.pumpAndSettle();

      expect(find.text('Enter the daemon address'), findsOneWidget);
    });

    testWidgets('invalid URL copy never uses a host example', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: DaemonSetupScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('daemon_setup_url_field')),
        'not a url',
      );
      await tester.tap(find.byKey(const Key('daemon_setup_test_button')));
      await tester.pumpAndSettle();

      expect(
        find.text('Enter the full address, including http:// or https://'),
        findsOneWidget,
      );
      _expectNoForbiddenCopy(tester);
    });

    testWidgets('renders the neutral English form on Android', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: CompozyTheme.darkTheme,
            locale: const Locale('en'),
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

      expect(find.text('Connect to the daemon'), findsOneWidget);
      _expectNoForbiddenCopy(tester);
    });
  });
}
