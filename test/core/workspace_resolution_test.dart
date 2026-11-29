import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:compozy_app/core/network/compozy_api_client.dart';
import 'package:compozy_app/core/presentation/workspace_catalog.dart';
import 'package:compozy_app/core/settings/settings.dart';
import 'package:compozy_app/core/settings/settings_repository.dart';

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

class _FakeApiClient implements CompozyApiClient {
  final Map<String, dynamic> response;

  _FakeApiClient(this.response);

  @override
  String get baseUrl => 'http://localhost:2123';

  @override
  String? get appToken => null;

  @override
  Dio get dio => Dio(BaseOptions(baseUrl: baseUrl));

  @override
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    return response;
  }

  @override
  Future<Map<String, dynamic>> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    return const <String, dynamic>{};
  }

  @override
  void updateAppToken(String? newAppToken) {}

  @override
  void updateBaseUrl(String newBaseUrl) {}

  @override
  void updateConfiguration({String? baseUrl, String? appToken}) {}

  @override
  void updateSettings(Settings settings) {}
}

ProviderContainer _container({
  required _InMemorySettingsRepository repository,
  List<Override> overrides = const [],
}) {
  final container = ProviderContainer(
    overrides: [
      settingsRepositoryProvider.overrideWithValue(repository),
      settingsProvider.overrideWith((ref) => SettingsNotifier(repository)),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  return container;
}

const _alpha = WorkspaceSummary(id: 'ws_alpha', name: 'Alpha');
const _beta = WorkspaceSummary(id: 'ws_beta', name: 'Beta');

void main() {
  group('ActiveWorkspace resolution', () {
    test('stored id wins and maps to the catalog name', () async {
      final repository = _InMemorySettingsRepository(
        const Settings(activeWorkspaceId: 'ws_beta'),
      );
      final container = _container(
        repository: repository,
        overrides: [
          workspaceCatalogProvider
              .overrideWith((ref) async => const [_alpha, _beta]),
        ],
      );

      final active = await container.read(activeWorkspaceProvider.future);

      expect(active.workspace, _beta);
      expect(active.label, 'Beta');
      expect(active.needsSelection, isFalse);
    });

    test('stored id missing from the catalog displays the id, never a guess',
        () async {
      final repository = _InMemorySettingsRepository(
        const Settings(activeWorkspaceId: 'ws_ghost'),
      );
      final container = _container(
        repository: repository,
        overrides: [
          workspaceCatalogProvider
              .overrideWith((ref) async => const [_alpha, _beta]),
        ],
      );

      final active = await container.read(activeWorkspaceProvider.future);

      expect(active.workspace?.id, 'ws_ghost');
      expect(active.workspace?.name, isNull);
      expect(active.label, 'ws_ghost');
    });

    test('no stored id and a single workspace selects it', () async {
      final repository = _InMemorySettingsRepository();
      final container = _container(
        repository: repository,
        overrides: [
          workspaceCatalogProvider.overrideWith((ref) async => const [_alpha]),
        ],
      );

      final active = await container.read(activeWorkspaceProvider.future);

      expect(active.workspace, _alpha);
      expect(active.needsSelection, isFalse);
      expect(active.label, 'Alpha');
    });

    test('no stored id and several workspaces asks for a selection', () async {
      final repository = _InMemorySettingsRepository();
      final container = _container(
        repository: repository,
        overrides: [
          workspaceCatalogProvider
              .overrideWith((ref) async => const [_alpha, _beta]),
        ],
      );

      final active = await container.read(activeWorkspaceProvider.future);

      expect(active.workspace, isNull);
      expect(active.needsSelection, isTrue);
      expect(active.available, const [_alpha, _beta]);
      expect(active.label, 'Select workspace');
    });

    test('no workspaces is a neutral empty state', () async {
      final repository = _InMemorySettingsRepository();
      final container = _container(
        repository: repository,
        overrides: [
          workspaceCatalogProvider.overrideWith((ref) async => const []),
        ],
      );

      final active = await container.read(activeWorkspaceProvider.future);

      expect(active.hasWorkspace, isFalse);
      expect(active.needsSelection, isFalse);
      expect(active.label, 'No workspace selected');
    });

    test('catalog failure degrades to the stored id, not a fabricated name',
        () async {
      final repository = _InMemorySettingsRepository(
        const Settings(activeWorkspaceId: 'ws_alpha'),
      );
      final container = _container(
        repository: repository,
        overrides: [
          workspaceCatalogProvider
              .overrideWith((ref) async => throw Exception('offline')),
        ],
      );

      final active = await container.read(activeWorkspaceProvider.future);

      expect(active.workspace?.id, 'ws_alpha');
      expect(active.label, 'ws_alpha');
    });

    test('catalog failure without a stored id stays neutral', () async {
      final repository = _InMemorySettingsRepository();
      final container = _container(
        repository: repository,
        overrides: [
          workspaceCatalogProvider
              .overrideWith((ref) async => throw Exception('offline')),
        ],
      );

      final active = await container.read(activeWorkspaceProvider.future);

      expect(active.hasWorkspace, isFalse);
      expect(active.label, 'No workspace selected');
    });

    test('persisting a workspace choice re-resolves the active workspace',
        () async {
      final repository = _InMemorySettingsRepository();
      final container = _container(
        repository: repository,
        overrides: [
          workspaceCatalogProvider
              .overrideWith((ref) async => const [_alpha, _beta]),
        ],
      );

      final before = await container.read(activeWorkspaceProvider.future);
      expect(before.needsSelection, isTrue);

      await container
          .read(settingsProvider.notifier)
          .updateActiveWorkspaceId('ws_beta');

      final after = await container.read(activeWorkspaceProvider.future);
      expect(after.workspace, _beta);
      expect(repository.cachedSettings!.activeWorkspaceId, 'ws_beta');
    });
  });

  group('workspaceCatalogProvider', () {
    test('parses the daemon workspace list and skips malformed entries',
        () async {
      final container = ProviderContainer(
        overrides: [
          compozyApiClientProvider.overrideWithValue(
            _FakeApiClient({
              'workspaces': [
                {
                  'id': 'ws_alpha',
                  'name': 'Alpha',
                  'root_dir': '/tmp/alpha',
                },
                {'id': 'ws_id_only', 'name': ''},
                {'name': 'missing id'},
                'not a map',
              ],
            }),
          ),
        ],
      );
      addTearDown(container.dispose);

      final workspaces = await container.read(workspaceCatalogProvider.future);

      expect(workspaces.length, 2);
      expect(workspaces.first.id, 'ws_alpha');
      expect(workspaces.first.name, 'Alpha');
      expect(workspaces.first.rootDir, '/tmp/alpha');
      expect(workspaces.last.id, 'ws_id_only');
      expect(workspaces.last.name, isNull);
      expect(workspaces.last.displayName, 'ws_id_only');
    });

    test('missing workspaces key yields an empty catalog', () async {
      final container = ProviderContainer(
        overrides: [
          compozyApiClientProvider
              .overrideWithValue(_FakeApiClient(const {})),
        ],
      );
      addTearDown(container.dispose);

      final workspaces = await container.read(workspaceCatalogProvider.future);

      expect(workspaces, isEmpty);
    });
  });
}
