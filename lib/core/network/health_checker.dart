import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/settings_repository.dart';
import 'api_exceptions.dart';
import 'compozy_api_client.dart';

/// The checker only depends on what a probe needs: the base URL and the token.
///
/// Watching the whole [settingsProvider] recreated the checker — and therefore
/// re-ran the probe — on unrelated writes such as a theme or language change.
final healthCheckerProvider = Provider<HealthChecker>((ref) {
  final apiClient = ref.watch(compozyApiClientProvider);
  final (baseUrl, _) = ref.watch(
    settingsProvider.select((settings) => (settings.baseUrl, settings.apiToken)),
  );
  return HealthChecker(apiClient: apiClient, baseUrl: baseUrl);
});

/// Client for checking connectivity and reachability of the CompozyOS daemon.
class HealthChecker {
  final CompozyApiClient? apiClient;
  final Dio _dio;
  final String _baseUrl;
  final bool? isAndroid;

  /// Failure detail from the most recent [checkHealth] probe.
  ///
  /// Cleared when a probe succeeds so the UI can explain the current outage
  /// without inventing a message.
  String? _lastError;

  /// The active base URL being checked.
  String get baseUrl => apiClient?.baseUrl ?? _baseUrl;

  /// Human-readable detail for the most recent failed probe, if any.
  String? get lastError => _lastError;

  HealthChecker({
    this.apiClient,
    Dio? dio,
    String? baseUrl,
    this.isAndroid,
  })  : _baseUrl = normalizeCompozyBaseUrl(
          baseUrl ??
              (dio != null && dio.options.baseUrl.isNotEmpty
                  ? dio.options.baseUrl
                  : null) ??
              apiClient?.baseUrl,
          isAndroid: isAndroid,
        ),
        _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: normalizeCompozyBaseUrl(
                  baseUrl ?? apiClient?.baseUrl,
                  isAndroid: isAndroid,
                ),
                connectTimeout: const Duration(seconds: 5),
                receiveTimeout: const Duration(seconds: 10),
              ),
            ) {
    if (dio != null) {
      if (_dio.options.baseUrl.isEmpty) {
        _dio.options.baseUrl = _baseUrl;
      } else {
        _dio.options.baseUrl =
            normalizeCompozyBaseUrl(_dio.options.baseUrl, isAndroid: isAndroid);
      }
    }
  }

  /// Performs a health check against the CompozyOS daemon OpenAPI endpoint.
  ///
  /// Returns `true` if the daemon responds with HTTP 200, `false` otherwise.
  /// The failure detail is retained in [lastError] for connection surfaces.
  Future<bool> checkHealth() async {
    if (apiClient != null) {
      try {
        final response = await apiClient!.get('/api/openapi.json');
        if (response.isNotEmpty) {
          _lastError = null;
          return true;
        }
        _lastError = 'The daemon returned an empty health response.';
        return false;
      } on CompozyApiException catch (e) {
        _lastError = _describeApiException(e);
        return false;
      } catch (_) {
        _lastError = 'The daemon returned an unexpected health response.';
        return false;
      }
    }

    try {
      final response = await _dio.get<dynamic>('/api/openapi.json');
      if (response.statusCode == 200) {
        _lastError = null;
        return true;
      }
      _lastError =
          'Unexpected response from the daemon (HTTP ${response.statusCode}).';
      return false;
    } on DioException catch (e) {
      _lastError = _describeDioException(e);
      return false;
    } catch (_) {
      _lastError = 'Could not reach $baseUrl.';
      return false;
    }
  }

  String _describeApiException(CompozyApiException error) {
    final status = error.statusCode;
    if (status != null && !error.message.contains('HTTP $status')) {
      return '${error.message} (HTTP $status)';
    }
    return error.message;
  }

  String _describeDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Timed out connecting to $baseUrl.';
      case DioExceptionType.connectionError:
        return 'Could not reach $baseUrl. Check that the daemon is running.';
      case DioExceptionType.badResponse:
        return 'Unexpected response from the daemon '
            '(HTTP ${error.response?.statusCode}).';
      default:
        return error.message ?? 'Could not reach $baseUrl.';
    }
  }
}
