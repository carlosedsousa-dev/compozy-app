import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:compozy_app/core/network/compozy_api_client.dart';
import 'package:compozy_app/core/settings/settings.dart';
import 'package:compozy_app/core/settings/settings_repository.dart';
import 'package:compozy_app/features/connection/presentation/connection_banner.dart';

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

/// Serves the health probe and counts how often it was actually performed.
class _CountingApiClient implements CompozyApiClient {
  int healthCalls = 0;
  String _baseUrl;
  String? _token;

  _CountingApiClient(this._baseUrl);

  @override
  String get baseUrl => _baseUrl;

  @override
  String? get appToken => _token;

  @override
  Dio get dio => throw UnsupportedError('The probe never uses the raw Dio.');

  @override
  void updateBaseUrl(String newBaseUrl) {
    _baseUrl = newBaseUrl;
  }

  @override
  void updateAppToken(String? newAppToken) {
    _token = newAppToken;
  }

  @override
  void updateConfiguration({String? baseUrl, String? appToken}) {
    if (baseUrl != null) _baseUrl = baseUrl;
    if (appToken != null) _token = appToken;
  }

  @override
  void updateSettings(Settings settings) {
    updateConfiguration(baseUrl: settings.baseUrl, appToken: settings.apiToken);
  }

  @override
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    healthCalls++;
    return const {'openapi': '3.0.0'};
  }

  @override
  Future<Map<String, dynamic>> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    throw UnsupportedError('The probe never posts.');
  }
}

void main() {
  late _InMemorySettingsRepository repository;
  late _CountingApiClient client;
  late ProviderContainer container;

  setUp(() {
    repository = _InMemorySettingsRepository(
      const Settings(baseUrl: 'http://192.168.0.10:2123'),
    );
    client = _CountingApiClient('http://192.168.0.10:2123');
    container = ProviderContainer(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(repository),
        settingsProvider.overrideWith((ref) => SettingsNotifier(repository)),
        compozyApiClientProvider.overrideWithValue(client),
      ],
    );
    addTearDown(container.dispose);
  });

  Future<ConnectionReport> readReport() async {
    final subscription = container.listen(connectionReportProvider, (_, _) {});
    addTearDown(subscription.close);
    final report = await container.read(connectionReportProvider.future);
    // Let any eager invalidation settle before the next assertion.
    await Future<void>.delayed(Duration.zero);
    return report;
  }

  test('theme and language changes do not re-probe the daemon', () async {
    final first = await readReport();
    expect(first.isOnline, isTrue);
    expect(client.healthCalls, 1);

    await container.read(settingsProvider.notifier).updateThemeMode(ThemeMode.light);
    await container.read(settingsProvider.notifier).updateLanguageCode('pt');
    await Future<void>.delayed(Duration.zero);

    final afterTheme = await container.read(connectionReportProvider.future);
    expect(afterTheme.isOnline, isTrue);
    expect(
      client.healthCalls,
      1,
      reason: 'A theme or language write must not invalidate the connection '
          'report, because neither is part of what a probe needs.',
    );
  });

  test('a base URL change does re-probe the daemon', () async {
    await readReport();
    expect(client.healthCalls, 1);

    await container
        .read(settingsProvider.notifier)
        .updateBaseUrl('http://192.168.0.11:2123');
    await Future<void>.delayed(Duration.zero);

    await container.read(connectionReportProvider.future);
    expect(
      client.healthCalls,
      2,
      reason: 'Changing the daemon address must invalidate the report.',
    );
  });

  test('a token change does re-probe the daemon', () async {
    await readReport();
    expect(client.healthCalls, 1);

    await container.read(settingsProvider.notifier).updateApiToken('secret');
    await Future<void>.delayed(Duration.zero);

    await container.read(connectionReportProvider.future);
    expect(
      client.healthCalls,
      2,
      reason: 'Authentication is part of the probe identity.',
    );
  });
}
