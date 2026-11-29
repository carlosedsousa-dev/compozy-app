import 'dart:convert';
import 'dart:typed_data';

import 'package:compozy_app/core/network/compozy_api_client.dart';
import 'package:compozy_app/core/network/daemon_status.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const String _statusPayload = '{"daemon":{"status":"running","version":"0.8.0"}}';

class _MockHttpClientAdapter implements HttpClientAdapter {
  final int statusCode;
  final String responseBody;
  final bool shouldThrow;
  RequestOptions? lastRequestOptions;

  _MockHttpClientAdapter({
    this.statusCode = 200,
    this.responseBody = _statusPayload,
    this.shouldThrow = false,
  });

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequestOptions = options;
    if (shouldThrow) {
      throw DioException(
        requestOptions: options,
        error: 'Connection refused',
        type: DioExceptionType.connectionError,
      );
    }
    return ResponseBody.fromString(
      responseBody,
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

CompozyApiClient _clientWith(_MockHttpClientAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'http://localhost:2123'));
  dio.httpClientAdapter = adapter;
  return CompozyApiClient(dio: dio);
}

Future<String?> _readVersion(_MockHttpClientAdapter adapter) async {
  final container = ProviderContainer(
    overrides: [
      compozyApiClientProvider.overrideWithValue(_clientWith(adapter)),
    ],
  );
  addTearDown(container.dispose);
  return container.read(daemonVersionProvider.future);
}

void main() {
  group('daemonStatusProvider', () {
    test('reads daemon.version from GET /api/status', () async {
      final adapter = _MockHttpClientAdapter();

      expect(await _readVersion(adapter), equals('0.8.0'));
      expect(adapter.lastRequestOptions?.path, equals('/api/status'));
      expect(adapter.lastRequestOptions?.method, equals('GET'));
    });

    test('unknown on an unreachable daemon instead of fabricating a value', () async {
      final adapter = _MockHttpClientAdapter(shouldThrow: true);

      expect(await _readVersion(adapter), isNull);
    });

    test('unknown on a failing status response', () async {
      final adapter = _MockHttpClientAdapter(
        statusCode: 500,
        responseBody: jsonEncode({'error': 'boom'}),
      );

      expect(await _readVersion(adapter), isNull);
    });

    test('unknown when the payload omits daemon.version', () async {
      final adapter = _MockHttpClientAdapter(
        responseBody: jsonEncode({
          'daemon': {'status': 'running'},
        }),
      );

      expect(await _readVersion(adapter), isNull);
    });
  });

  group('parseDaemonVersion', () {
    test('trims the reported version', () {
      expect(
        parseDaemonVersion({
          'daemon': {'version': '  0.8.0 '},
        }),
        equals('0.8.0'),
      );
    });

    test('rejects blank, missing and non map payloads', () {
      expect(parseDaemonVersion({'daemon': {'version': '   '}}), isNull);
      expect(parseDaemonVersion({'daemon': <String, dynamic>{}}), isNull);
      expect(parseDaemonVersion({'daemon': 'running'}), isNull);
      expect(parseDaemonVersion(<String, dynamic>{}), isNull);
    });
  });
}
