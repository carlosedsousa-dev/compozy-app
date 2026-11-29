import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:compozy_app/core/i18n/app_strings.dart';
import 'package:compozy_app/core/network/compozy_api_client.dart';
import 'package:compozy_app/core/network/health_checker.dart';
import 'package:compozy_app/core/presentation/settings_route.dart';
import 'package:compozy_app/core/presentation/workspace_catalog.dart';
import 'package:compozy_app/core/settings/settings.dart';
import 'package:compozy_app/core/settings/settings_repository.dart';
import 'package:compozy_app/core/theme/compozy_theme.dart';
import 'package:compozy_app/features/connection/presentation/connection_banner.dart';
import 'package:compozy_app/features/settings/presentation/about_settings_page.dart';
import 'package:dio/dio.dart';

/// Serves (or refuses) `GET /api/status` without touching the network.
class _StatusAdapter implements HttpClientAdapter {
  final int statusCode;
  final String body;

  _StatusAdapter({
    this.statusCode = 200,
    this.body = '{"daemon":{"status":"running","version":"0.8.0"}}',
  });

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (statusCode >= 400) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: Response(requestOptions: options, statusCode: statusCode),
      );
    }
    return ResponseBody.fromString(
      body,
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

CompozyApiClient _statusClient(_StatusAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'http://localhost:2123'));
  dio.httpClientAdapter = adapter;
  return CompozyApiClient(dio: dio);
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

class _FakeHealthChecker extends HealthChecker {
  final bool healthy;

  _FakeHealthChecker({required this.healthy})
    : super(baseUrl: 'http://192.168.0.10:2123');

  @override
  Future<bool> checkHealth() async => healthy;
}

/// Mirrors the app wiring: the locale follows the persisted language override.
class _LocalizedSettingsHost extends ConsumerWidget {
  const _LocalizedSettingsHost();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return MaterialApp(
      theme: CompozyTheme.darkTheme,
      darkTheme: CompozyTheme.darkTheme,
      themeMode: ThemeMode.dark,
      locale: appLocaleOverride(settings.languageCode),
      supportedLocales: supportedAppLocales,
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        AppStrings.delegate,
      ],
      home: const CompozySettingsRoute(),
    );
  }
}

Widget _host(
  _InMemorySettingsRepository repository, {
  List<Override> overrides = const [],
  List<WorkspaceSummary> workspaces = const [],
}) {
  return ProviderScope(
    overrides: [
      settingsRepositoryProvider.overrideWithValue(repository),
      settingsProvider.overrideWith((ref) => SettingsNotifier(repository)),
      connectionStatusProvider.overrideWith((ref) => Future.value(true)),
      workspaceCatalogProvider.overrideWith((ref) async => workspaces),
      // Offline by default: the About row stays hidden unless a test serves
      // /api/status, so no case depends on a reachable daemon.
      compozyApiClientProvider.overrideWithValue(
        _statusClient(_StatusAdapter(statusCode: 503)),
      ),
      ...overrides,
    ],
    child: const _LocalizedSettingsHost(),
  );
}

void _usePhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _openCategory(WidgetTester tester, String id) async {
  final finder = find.byKey(Key('settings_category_$id'));
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _backToIndex(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('settings_subpage_back_button')));
  await tester.pumpAndSettle();
  expect(find.byKey(const Key('settings_screen')), findsOneWidget);
}

void main() {
  group('Settings category index', () {
    testWidgets('lists all five categories with truthful current values', (
      tester,
    ) async {
      _usePhoneViewport(tester);
      final repository = _InMemorySettingsRepository(
        const Settings(baseUrl: 'http://192.168.0.10:2123'),
      );

      await tester.pumpWidget(_host(repository));
      await tester.pumpAndSettle();

      expect(find.text('Configurações'), findsNothing);
      expect(find.text('Settings'), findsOneWidget);

      for (final id in [
        'daemon',
        'appearance',
        'language',
        'guide',
        'about',
      ]) {
        expect(find.byKey(Key('settings_category_$id')), findsOneWidget);
      }

      expect(find.text('Daemon'), findsOneWidget);
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('Language'), findsOneWidget);
      expect(find.text('How to connect'), findsOneWidget);
      expect(find.text('About'), findsOneWidget);

      // One-line descriptions.
      expect(
        find.text('Base URL, token, connection and workspace.'),
        findsOneWidget,
      );
      expect(find.text('Theme used across the app.'), findsOneWidget);
      expect(find.text('Language used by the interface.'), findsOneWidget);
      expect(
        find.text('The three steps to connect this app to CompozyOS.'),
        findsOneWidget,
      );
      expect(find.text('Version, license and repository.'), findsOneWidget);

      // Cheap, truthful values only.
      expect(find.text('192.168.0.10'), findsOneWidget);
      expect(find.text('Dark'), findsOneWidget);
      expect(find.text('System'), findsOneWidget);
      expect(find.text('v0.2.0'), findsOneWidget);
    });

    testWidgets('every category opens a subpage with back to the index', (
      tester,
    ) async {
      _usePhoneViewport(tester);
      final repository = _InMemorySettingsRepository();

      await tester.pumpWidget(_host(repository));
      await tester.pumpAndSettle();

      await _openCategory(tester, 'daemon');
      expect(find.byKey(const Key('settings_base_url_field')), findsOneWidget);
      expect(find.byKey(const Key('settings_api_token_field')), findsOneWidget);
      expect(find.byKey(const Key('settings_workspace_field')), findsOneWidget);
      expect(
        find.byKey(const Key('settings_subpage_back_button')),
        findsOneWidget,
      );
      await _backToIndex(tester);

      await _openCategory(tester, 'appearance');
      expect(
        find.byKey(const Key('settings_theme_mode_toggle')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('theme_option_dark')), findsOneWidget);
      expect(find.byKey(const Key('theme_option_light')), findsOneWidget);
      expect(find.byKey(const Key('theme_option_system')), findsOneWidget);
      // The segmented selector is localized, not hardcoded English.
      expect(find.text('Dark'), findsOneWidget);
      expect(find.text('Light'), findsOneWidget);
      expect(find.text('System'), findsOneWidget);
      await _backToIndex(tester);

      await _openCategory(tester, 'language');
      expect(
        find.byKey(const Key('settings_language_selector')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('language_option_system')), findsOneWidget);
      expect(find.byKey(const Key('language_option_en')), findsOneWidget);
      expect(find.byKey(const Key('language_option_pt')), findsOneWidget);
      await _backToIndex(tester);

      // "How to connect" replays the first-run guide, then closes back here.
      await _openCategory(tester, 'guide');
      expect(find.byKey(const Key('onboarding_guide')), findsOneWidget);
      expect(
        find.text('The three steps to connect this app to CompozyOS.'),
        findsNothing,
      );
      await tester.tap(find.byKey(const Key('onboarding_close')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('settings_screen')), findsOneWidget);

      await _openCategory(tester, 'about');
      expect(find.byKey(const Key('settings_about_app_name')), findsOneWidget);
      expect(find.byKey(const Key('settings_about_version')), findsOneWidget);
      expect(find.byKey(const Key('settings_about_license')), findsOneWidget);
      await _backToIndex(tester);
    });
  });

  group('Daemon category', () {
    testWidgets('keeps validation, connection test and reset behaviour', (
      tester,
    ) async {
      _usePhoneViewport(tester);
      final repository = _InMemorySettingsRepository(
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
          repository,
          overrides: [
            settingsProvider.overrideWith((ref) {
              notifier = SettingsNotifier(repository);
              return notifier;
            }),
            healthCheckerProvider.overrideWithValue(
              _FakeHealthChecker(healthy: true),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      await _openCategory(tester, 'daemon');

      // Validation still guards the base URL.
      final baseUrlField = find.byKey(const Key('settings_base_url_field'));
      await tester.enterText(baseUrlField, 'ftp://');
      await tester.pumpAndSettle();
      expect(
        find.text('The URL scheme must be http:// or https://'),
        findsOneWidget,
      );

      await tester.enterText(baseUrlField, '   ');
      await tester.pumpAndSettle();
      expect(find.text('Base URL is required'), findsOneWidget);

      await tester.enterText(baseUrlField, 'http://192.168.0.10:2123');
      await tester.pumpAndSettle();

      // Connection test keeps its success feedback.
      await tester.tap(
        find.byKey(const Key('settings_test_connection_button')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('connection_test_success_banner')),
        findsOneWidget,
      );
      expect(find.text('Daemon is reachable (HTTP 200 OK)'), findsOneWidget);

      // Reset restores the daemon defaults without touching other categories.
      final resetButton = find.byKey(const Key('settings_reset_button'));
      await tester.ensureVisible(resetButton);
      await tester.pumpAndSettle();
      await tester.tap(resetButton);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('confirm_reset_defaults_dialog')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('confirm_reset_defaults_button')));
      await tester.pumpAndSettle();

      expect(notifier.state.baseUrl, defaultCompozyBaseUrl());
      expect(notifier.state.apiToken, isNull);
      expect(notifier.state.activeWorkspaceId, isNull);
      expect(notifier.state.themeMode, ThemeMode.light);
      expect(notifier.state.languageCode, 'en');
      expect(find.text('Settings reset to defaults'), findsOneWidget);
    });

    testWidgets('workspace picker uses only daemon-reported workspaces', (
      tester,
    ) async {
      _usePhoneViewport(tester);
      final repository = _InMemorySettingsRepository();

      await tester.pumpWidget(
        _host(
          repository,
          workspaces: const [
            WorkspaceSummary(id: 'ws_design', name: 'Design Workspace'),
            WorkspaceSummary(id: 'ws_app'),
          ],
        ),
      );
      await tester.pumpAndSettle();
      await _openCategory(tester, 'daemon');

      expect(
        find.byKey(const Key('settings_workspace_option_ws_design')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('settings_workspace_option_ws_app')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('settings_workspace_option_none')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const Key('settings_workspace_option_ws_app')),
      );
      await tester.pumpAndSettle();

      final workspaceField = find.byKey(const Key('settings_workspace_field'));
      expect(
        tester.widget<TextFormField>(workspaceField).controller?.text,
        'ws_app',
      );
    });
  });

  group('About category', () {
    testWidgets(
      'shows version and license and hides the daemon row when unknown',
      (tester) async {
        _usePhoneViewport(tester);
        final repository = _InMemorySettingsRepository();

        await tester.pumpWidget(_host(repository));
        await tester.pumpAndSettle();
        await _openCategory(tester, 'about');

        expect(find.text('compozy-app'), findsOneWidget);
        expect(find.text('v0.2.0 · beta'), findsOneWidget);
        expect(find.text('MIT'), findsOneWidget);
        expect(find.text('Released under the MIT license.'), findsOneWidget);
        expect(
          find.text('https://github.com/carlosedsousa-dev/compozy-app'),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('settings_about_daemon_version')),
          findsNothing,
        );
        // No fabricated placeholder stands in for the missing version.
        expect(find.text('vunknown'), findsNothing);
        expect(find.text('Daemon version'), findsNothing);
      },
    );

    testWidgets('renders the daemon version reported by GET /api/status', (
      tester,
    ) async {
      _usePhoneViewport(tester);
      final repository = _InMemorySettingsRepository();

      await tester.pumpWidget(
        _host(
          repository,
          overrides: [
            compozyApiClientProvider.overrideWithValue(
              _statusClient(_StatusAdapter()),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      await _openCategory(tester, 'about');

      expect(
        find.byKey(const Key('settings_about_daemon_version')),
        findsOneWidget,
      );
      expect(find.text('Daemon version'), findsOneWidget);
      expect(find.text('v0.8.0'), findsOneWidget);
    });

    testWidgets('hides the daemon row when /api/status fails', (tester) async {
      _usePhoneViewport(tester);
      final repository = _InMemorySettingsRepository();

      await tester.pumpWidget(
        _host(
          repository,
          overrides: [
            compozyApiClientProvider.overrideWithValue(
              _statusClient(
                _StatusAdapter(
                  statusCode: 500,
                  body: jsonEncode({'error': 'boom'}),
                ),
              ),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      await _openCategory(tester, 'about');

      expect(
        find.byKey(const Key('settings_about_daemon_version')),
        findsNothing,
      );
      expect(find.text('Daemon version'), findsNothing);
    });

    testWidgets('renders the daemon version only when one is supplied', (
      tester,
    ) async {
      _usePhoneViewport(tester);

      await tester.pumpWidget(
        MaterialApp(
          theme: CompozyTheme.darkTheme,
          home: const AboutSettingsPage(daemonVersion: '0.8.0'),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('settings_about_daemon_version')),
        findsOneWidget,
      );
      expect(find.text('v0.8.0'), findsOneWidget);
    });
  });

  group('Language category', () {
    testWidgets(
      'a language switch on the subpage updates the index immediately',
      (tester) async {
        _usePhoneViewport(tester);
        final repository = _InMemorySettingsRepository();

        await tester.pumpWidget(_host(repository));
        await tester.pumpAndSettle();

        await _openCategory(tester, 'language');
        await tester.tap(find.byKey(const Key('language_option_pt')));
        await tester.pumpAndSettle();

        expect(repository.cachedSettings?.languageCode, 'pt');

        await _backToIndex(tester);

        // The index is already in Portuguese and the value row reflects it.
        expect(find.text('Configurações'), findsOneWidget);
        expect(find.text('Aparência'), findsOneWidget);
        expect(find.text('Idioma'), findsOneWidget);
        expect(find.text('Sobre'), findsOneWidget);
        expect(find.text('Português (Brasil)'), findsOneWidget);
        expect(find.text('Language'), findsNothing);
      },
    );
  });

  group('narrow viewports', () {
    testWidgets('320dp renders the index and every subpage without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repository = _InMemorySettingsRepository(
        const Settings(languageCode: 'pt'),
      );

      await tester.pumpWidget(_host(repository));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('settings_category_about')), findsOneWidget);

      for (final id in ['daemon', 'appearance', 'language', 'about']) {
        await _openCategory(tester, id);
        await _backToIndex(tester);
      }
    });
  });

  group('pt-BR Settings surface', () {
    testWidgets('index and every subpage render without English leakage', (
      tester,
    ) async {
      _usePhoneViewport(tester);
      final repository = _InMemorySettingsRepository(
        const Settings(languageCode: 'pt'),
      );

      await tester.pumpWidget(_host(repository));
      await tester.pumpAndSettle();

      // Index
      expect(find.text('Configurações'), findsOneWidget);
      expect(
        find.text(
          'Daemon, aparência, idioma, guia de conexão e informações do app.',
        ),
        findsOneWidget,
      );
      expect(find.text('Aparência'), findsOneWidget);
      expect(find.text('Idioma'), findsOneWidget);
      expect(find.text('Sobre'), findsOneWidget);
      expect(find.text('Escuro'), findsOneWidget);
      expect(find.text('Appearance'), findsNothing);
      expect(find.text('Language'), findsNothing);
      expect(find.text('About'), findsNothing);

      // Daemon
      await _openCategory(tester, 'daemon');
      expect(find.text('Conexão'), findsOneWidget);
      expect(find.text('URL base'), findsOneWidget);
      expect(find.text('Autenticação'), findsOneWidget);
      expect(find.text('Token da API'), findsOneWidget);
      expect(find.text('Workspace'), findsOneWidget);
      expect(find.text('Testar conexão'), findsOneWidget);
      expect(find.text('Salvar alterações'), findsOneWidget);
      expect(find.text('Restaurar padrões'), findsOneWidget);
      expect(find.text('Connection'), findsNothing);
      expect(find.text('Base URL'), findsNothing);
      expect(find.text('Test connection'), findsNothing);
      expect(find.text('Save changes'), findsNothing);
      expect(find.text('Reset to defaults'), findsNothing);
      await _backToIndex(tester);

      // Appearance
      await _openCategory(tester, 'appearance');
      expect(find.text('Tema'), findsOneWidget);
      expect(find.text('Escuro'), findsOneWidget);
      expect(find.text('Claro'), findsOneWidget);
      expect(find.text('Sistema'), findsOneWidget);
      expect(find.text('Theme'), findsNothing);
      expect(find.text('Dark'), findsNothing);
      expect(find.text('Light'), findsNothing);
      await _backToIndex(tester);

      // Language
      await _openCategory(tester, 'language');
      expect(find.text('Idioma'), findsOneWidget);
      expect(find.text('Inglês'), findsOneWidget);
      expect(find.text('Português (Brasil)'), findsOneWidget);
      expect(find.text('Follow the device language'), findsNothing);
      expect(find.text('English'), findsNothing);
      await _backToIndex(tester);

      // How to connect
      expect(find.text('Como conectar'), findsOneWidget);
      await _openCategory(tester, 'guide');
      expect(find.text('Como conectar'), findsNothing);
      expect(find.text('Conectar ao CompozyOS'), findsOneWidget);
      expect(find.text('How to connect'), findsNothing);
      await tester.tap(find.byKey(const Key('onboarding_close')));
      await tester.pumpAndSettle();

      // About
      await _openCategory(tester, 'about');
      expect(find.text('Sobre'), findsOneWidget);
      expect(find.text('Versão'), findsOneWidget);
      expect(find.text('Licença'), findsOneWidget);
      expect(find.text('Repositório'), findsOneWidget);
      expect(find.text('Distribuído sob a licença MIT.'), findsOneWidget);
      expect(find.text('Version'), findsNothing);
      expect(find.text('License'), findsNothing);
      expect(find.text('Repository'), findsNothing);
      await _backToIndex(tester);
    });
  });
}
