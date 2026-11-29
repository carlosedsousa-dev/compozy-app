import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:compozy_app/core/network/health_checker.dart';
import 'package:compozy_app/core/theme/compozy_theme.dart';
import 'package:compozy_app/features/connection/presentation/connection_banner.dart';

class _FakeHealthChecker extends HealthChecker {
  final bool healthy;
  final String? detail;

  _FakeHealthChecker({required this.healthy, this.detail})
      : super(baseUrl: 'http://localhost:2123');

  @override
  Future<bool> checkHealth() async => healthy;

  @override
  String? get lastError => detail;
}

class _ThrowingAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    throw DioException(
      requestOptions: options,
      error: 'Connection refused',
      type: DioExceptionType.connectionError,
    );
  }

  @override
  void close({bool force = false}) {}
}

Widget _host(
  Widget child, {
  List<Override> overrides = const [],
}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      theme: CompozyTheme.darkTheme,
      home: Scaffold(body: Center(child: child)),
    ),
  );
}

void main() {
  group('ConnectionStatusPill', () {
    testWidgets('renders the online pill when the report is healthy',
        (tester) async {
      await tester.pumpWidget(
        _host(
          const ConnectionStatusPill(),
          overrides: [
            connectionReportProvider
                .overrideWith((ref) async => const ConnectionReport.online()),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('connection_pill_online')), findsOneWidget);
      expect(find.text('online'), findsOneWidget);
      final text = tester.widget<Text>(find.text('online'));
      expect(text.style?.color, CompozyColors.success);
    });

    testWidgets('renders the offline pill when the report is unhealthy',
        (tester) async {
      await tester.pumpWidget(
        _host(
          const ConnectionStatusPill(),
          overrides: [
            connectionReportProvider.overrideWith(
              (ref) async => const ConnectionReport.offline('Connection refused'),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('connection_pill_offline')), findsOneWidget);
      expect(find.text('offline'), findsOneWidget);
      final text = tester.widget<Text>(find.text('offline'));
      expect(text.style?.color, CompozyColors.danger);
    });

    testWidgets('unknown state renders a neutral Checking… pill, never offline',
        (tester) async {
      final pending = Completer<ConnectionReport>();
      addTearDown(() {
        if (!pending.isCompleted) {
          pending.complete(const ConnectionReport.online());
        }
      });

      await tester.pumpWidget(
        _host(
          const ConnectionStatusPill(),
          overrides: [
            connectionReportProvider.overrideWith((ref) => pending.future),
          ],
        ),
      );
      await tester.pump();

      expect(find.byKey(const Key('connection_pill_checking')), findsOneWidget);
      expect(find.text('Checking…'), findsOneWidget);
      expect(find.byKey(const Key('connection_pill_offline')), findsNothing);
      expect(find.text('offline'), findsNothing);
      final text = tester.widget<Text>(find.text('Checking…'));
      expect(text.style?.color, CompozyColors.muted);
    });

    testWidgets('tapping the pill invokes onTap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(
          ConnectionStatusPill(onTap: () => taps++),
          overrides: [
            connectionReportProvider
                .overrideWith((ref) async => const ConnectionReport.online()),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('connection_pill_online')));
      await tester.pump();
      expect(taps, 1);
    });
  });

  group('connectionReportProvider', () {
    test('keeps the health failure detail', () async {
      final container = ProviderContainer(
        overrides: [
          healthCheckerProvider.overrideWithValue(
            _FakeHealthChecker(
              healthy: false,
              detail: 'Could not reach http://localhost:2123. '
                  'Check that the daemon is running.',
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      final report = await container.read(connectionReportProvider.future);

      expect(report.isOnline, isFalse);
      expect(
        report.error,
        'Could not reach http://localhost:2123. '
        'Check that the daemon is running.',
      );
    });

    test('successful probe clears the error detail', () async {
      final container = ProviderContainer(
        overrides: [
          healthCheckerProvider
              .overrideWithValue(_FakeHealthChecker(healthy: true)),
        ],
      );
      addTearDown(container.dispose);

      final report = await container.read(connectionReportProvider.future);

      expect(report.isOnline, isTrue);
      expect(report.error, isNull);
    });

    test('boolean compatibility provider mirrors the report', () async {
      final container = ProviderContainer(
        overrides: [
          connectionReportProvider.overrideWith(
            (ref) async => const ConnectionReport.offline('nope'),
          ),
        ],
      );
      addTearDown(container.dispose);

      expect(await container.read(connectionStatusProvider.future), isFalse);
    });
  });

  group('HealthChecker.lastError', () {
    test('retains a message for a failed probe', () async {
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:2123'));
      dio.httpClientAdapter = _ThrowingAdapter();
      final checker = HealthChecker(dio: dio);

      final healthy = await checker.checkHealth();

      expect(healthy, isFalse);
      expect(checker.lastError, isNotNull);
      expect(checker.lastError, contains('http://localhost:2123'));
    });
  });
}
