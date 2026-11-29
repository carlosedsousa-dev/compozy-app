import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:compozy_app/core/i18n/app_strings.dart';
import 'package:compozy_app/core/presentation/workspace_catalog.dart';
import 'package:compozy_app/core/settings/settings.dart';
import 'package:compozy_app/core/settings/settings_repository.dart';
import 'package:compozy_app/core/theme/compozy_theme.dart';
import 'package:compozy_app/features/onboarding/presentation/onboarding_screen.dart';
import 'package:compozy_app/features/settings/presentation/settings_screen.dart';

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

Widget _host(_InMemorySettingsRepository repository, {Locale? locale}) {
  return ProviderScope(
    overrides: [
      settingsRepositoryProvider.overrideWithValue(repository),
      settingsProvider.overrideWith((ref) => SettingsNotifier(repository)),
      workspaceCatalogProvider.overrideWith((ref) async => const []),
    ],
    child: MaterialApp(
      theme: CompozyTheme.darkTheme,
      locale: locale,
      supportedLocales: supportedAppLocales,
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        AppStrings.delegate,
      ],
      home: const SettingsScreen(),
    ),
  );
}

Future<void> _tapRow(WidgetTester tester, Key key) async {
  final finder = find.byKey(key);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _openCategory(WidgetTester tester, String id) {
  return _tapRow(tester, Key('settings_category_$id'));
}

void main() {
  testWidgets('language rows default to system follow and persist the choice', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = _InMemorySettingsRepository();

    await tester.pumpWidget(_host(repository));
    await tester.pumpAndSettle();

    await _openCategory(tester, 'language');

    expect(find.byKey(const Key('settings_language_selector')), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Follow the device language'), findsOneWidget);

    await _tapRow(tester, const Key('language_option_pt'));
    expect(repository.cachedSettings?.languageCode, 'pt');

    await _tapRow(tester, const Key('language_option_en'));
    expect(repository.cachedSettings?.languageCode, 'en');

    await _tapRow(tester, const Key('language_option_system'));
    expect(repository.cachedSettings?.languageCode, isNull);
  });

  testWidgets('replay onboarding opens the intro and closing returns to settings', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = _InMemorySettingsRepository(
      const Settings(hasSeenOnboarding: true),
    );

    await tester.pumpWidget(_host(repository));
    await tester.pumpAndSettle();

    await _openCategory(tester, 'onboarding');
    await _tapRow(tester, const Key('settings_replay_onboarding_button'));

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.byKey(const Key('onboarding_screen')), findsOneWidget);

    await tester.tap(find.byKey(const Key('onboarding_skip')));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsNothing);
    // Back on the onboarding category, then back on the index.
    expect(
      find.byKey(const Key('settings_replay_onboarding_button')),
      findsOneWidget,
    );

    await _tapRow(tester, const Key('settings_subpage_back_button'));

    expect(find.byKey(const Key('settings_screen')), findsOneWidget);
    // Replaying never clears the persisted flag.
    expect(repository.cachedSettings?.hasSeenOnboarding, isTrue);
  });

  testWidgets('language rows are Portuguese under pt-BR', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _host(_InMemorySettingsRepository(), locale: const Locale('pt', 'BR')),
    );
    await tester.pumpAndSettle();

    await _openCategory(tester, 'language');

    expect(find.text('Idioma'), findsOneWidget);
    expect(find.text('Sistema'), findsOneWidget);
    expect(find.text('Português (Brasil)'), findsOneWidget);

    await _tapRow(tester, const Key('settings_subpage_back_button'));
    await _openCategory(tester, 'onboarding');

    expect(find.text('Rever introdução'), findsOneWidget);
  });
}
