import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:compozy_app/core/presentation/workspace_catalog.dart';
import 'package:compozy_app/core/settings/settings.dart';
import 'package:compozy_app/core/settings/settings_repository.dart';
import 'package:compozy_app/core/theme/compozy_theme.dart';
import 'package:compozy_app/features/connection/presentation/connection_banner.dart';
import 'package:compozy_app/features/connection/presentation/connection_status_modal.dart';
import 'package:compozy_app/features/settings/presentation/settings_screen.dart';

class _InMemorySettingsRepository implements SettingsRepository {
  Settings _settings;

  _InMemorySettingsRepository([Settings? initial])
      : _settings = initial ?? const Settings(hasConfirmedConnection: true);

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

Widget _app({
  required _InMemorySettingsRepository repository,
  required List<Override> overrides,
}) {
  return ProviderScope(
    overrides: [
      settingsRepositoryProvider.overrideWithValue(repository),
      settingsProvider.overrideWith((ref) => SettingsNotifier(repository)),
      ...overrides,
    ],
    child: MaterialApp(
      theme: CompozyTheme.darkTheme,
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
  );
}

Future<void> _openModal(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('open_connection_modal')));
  await tester.pumpAndSettle();
}

void _useViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

const _designWorkspace = WorkspaceSummary(
  id: 'ws_design',
  name: 'Design Workspace',
);

void main() {
  testWidgets('mobile sheet shows status, base URL, workspace and three actions',
      (tester) async {
    _useViewport(tester, const Size(400, 800));
    final repository = _InMemorySettingsRepository(
      const Settings(
        baseUrl: 'http://localhost:2123',
        activeWorkspaceId: 'ws_design',
        hasConfirmedConnection: true,
      ),
    );

    await tester.pumpWidget(
      _app(
        repository: repository,
        overrides: [
          connectionReportProvider
              .overrideWith((ref) async => const ConnectionReport.online()),
          activeWorkspaceProvider.overrideWith(
            (ref) async => const ActiveWorkspace(workspace: _designWorkspace),
          ),
        ],
      ),
    );
    await _openModal(tester);

    expect(find.byKey(const Key('connection_modal')), findsOneWidget);
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Daemon connection'), findsOneWidget);
    expect(find.byKey(const Key('connection_modal_status')), findsOneWidget);
    expect(find.text('Online'), findsWidgets);
    expect(find.text('http://localhost:2123'), findsOneWidget);
    expect(find.text('Design Workspace'), findsOneWidget);
    expect(find.text('ws_design'), findsOneWidget);
    expect(find.byKey(const Key('connection_modal_error')), findsNothing);
    expect(find.byKey(const Key('connection_modal_retry')), findsOneWidget);
    expect(find.byKey(const Key('connection_modal_settings')), findsOneWidget);
    expect(find.byKey(const Key('connection_modal_disconnect')), findsOneWidget);
  });

  testWidgets('offline sheet shows the retained last error', (tester) async {
    _useViewport(tester, const Size(400, 800));
    final repository = _InMemorySettingsRepository();

    await tester.pumpWidget(
      _app(
        repository: repository,
        overrides: [
          connectionReportProvider.overrideWith(
            (ref) async => const ConnectionReport.offline(
              'Could not reach http://localhost:2123. '
              'Check that the daemon is running.',
            ),
          ),
          activeWorkspaceProvider
              .overrideWith((ref) async => const ActiveWorkspace()),
        ],
      ),
    );
    await _openModal(tester);

    expect(find.text('Offline'), findsWidgets);
    expect(find.byKey(const Key('connection_modal_error')), findsOneWidget);
    expect(
      find.textContaining('Could not reach http://localhost:2123'),
      findsOneWidget,
    );
    expect(find.text('No workspace selected'), findsOneWidget);
  });

  testWidgets('unknown state shows Checking… instead of offline',
      (tester) async {
    _useViewport(tester, const Size(400, 800));
    final repository = _InMemorySettingsRepository();
    final pending = Completer<ConnectionReport>();
    addTearDown(() {
      if (!pending.isCompleted) {
        pending.complete(const ConnectionReport.online());
      }
    });

    await tester.pumpWidget(
      _app(
        repository: repository,
        overrides: [
          connectionReportProvider.overrideWith((ref) => pending.future),
          activeWorkspaceProvider
              .overrideWith((ref) async => const ActiveWorkspace()),
        ],
      ),
    );
    await tester.tap(find.byKey(const Key('open_connection_modal')));
    await tester.pump();

    expect(find.text('Checking…'), findsWidgets);
    expect(find.text('Offline'), findsNothing);
    expect(find.byKey(const Key('connection_modal_error')), findsNothing);
    final retry = tester.widget<ElevatedButton>(
      find.byKey(const Key('connection_modal_retry')),
    );
    expect(retry.onPressed, isNull);
  });

  testWidgets('Retry re-probes and replaces the offline state', (tester) async {
    _useViewport(tester, const Size(400, 800));
    final repository = _InMemorySettingsRepository();
    var probes = 0;

    await tester.pumpWidget(
      _app(
        repository: repository,
        overrides: [
          connectionReportProvider.overrideWith((ref) async {
            probes++;
            if (probes == 1) {
              return const ConnectionReport.offline('Connection refused');
            }
            return const ConnectionReport.online();
          }),
          activeWorkspaceProvider
              .overrideWith((ref) async => const ActiveWorkspace()),
        ],
      ),
    );
    await _openModal(tester);

    expect(find.text('Offline'), findsWidgets);
    expect(find.text('Connection refused'), findsOneWidget);

    await tester.tap(find.byKey(const Key('connection_modal_retry')));
    await tester.pumpAndSettle();

    expect(probes, 2);
    expect(find.text('Online'), findsWidgets);
    expect(find.byKey(const Key('connection_modal_error')), findsNothing);
    expect(find.text('Connection refused'), findsNothing);
  });

  testWidgets('Open Settings closes the modal and pushes the settings screen',
      (tester) async {
    _useViewport(tester, const Size(400, 800));
    final repository = _InMemorySettingsRepository();

    await tester.pumpWidget(
      _app(
        repository: repository,
        overrides: [
          connectionReportProvider
              .overrideWith((ref) async => const ConnectionReport.online()),
          activeWorkspaceProvider
              .overrideWith((ref) async => const ActiveWorkspace()),
        ],
      ),
    );
    await _openModal(tester);

    await tester.tap(find.byKey(const Key('connection_modal_settings')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('connection_modal')), findsNothing);
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.byKey(const Key('settings_screen')), findsOneWidget);
    expect(find.byKey(const Key('settings_category_daemon')), findsOneWidget);
  });

  testWidgets('Disconnect asks for confirmation and clears the confirmed flag',
      (tester) async {
    _useViewport(tester, const Size(400, 800));
    final repository = _InMemorySettingsRepository(
      const Settings(hasConfirmedConnection: true),
    );

    await tester.pumpWidget(
      _app(
        repository: repository,
        overrides: [
          connectionReportProvider
              .overrideWith((ref) async => const ConnectionReport.online()),
          activeWorkspaceProvider
              .overrideWith((ref) async => const ActiveWorkspace()),
        ],
      ),
    );
    await _openModal(tester);

    await tester.tap(find.byKey(const Key('connection_modal_disconnect')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('connection_disconnect_confirmation')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('connection_disconnect_cancel')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('connection_disconnect_confirmation')),
      findsNothing,
    );
    expect(find.byKey(const Key('connection_modal')), findsOneWidget);
    expect(repository.cachedSettings!.hasConfirmedConnection, isTrue);

    await tester.tap(find.byKey(const Key('connection_modal_disconnect')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('connection_disconnect_confirm')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('connection_modal')), findsNothing);
    expect(repository.cachedSettings!.hasConfirmedConnection, isFalse);
    final persisted = await repository.loadSettings();
    expect(persisted.hasConfirmedConnection, isFalse);
  });

  testWidgets('wide viewports present the same surface as a dialog',
      (tester) async {
    _useViewport(tester, const Size(1024, 768));
    final repository = _InMemorySettingsRepository();

    await tester.pumpWidget(
      _app(
        repository: repository,
        overrides: [
          connectionReportProvider
              .overrideWith((ref) async => const ConnectionReport.online()),
          activeWorkspaceProvider
              .overrideWith((ref) async => const ActiveWorkspace()),
        ],
      ),
    );
    await _openModal(tester);

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byKey(const Key('connection_modal')), findsOneWidget);
    expect(find.byKey(const Key('connection_modal_retry')), findsOneWidget);
  });
}
