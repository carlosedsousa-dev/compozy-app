import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'compozy_api_client.dart';

/// Version reported by the daemon under `daemon.version` in `GET /api/status`.
///
/// Tolerant by design: an unreachable daemon, an unexpected payload or a
/// missing version resolves to `null`. Settings surfaces hide the row instead
/// of fabricating a version or printing "unknown".
final daemonVersionProvider = FutureProvider<String?>((ref) async {
  final apiClient = ref.watch(compozyApiClientProvider);
  try {
    return parseDaemonVersion(await apiClient.get('/api/status'));
  } catch (_) {
    return null;
  }
});

/// Reads `daemon.version` from an `/api/status` payload.
///
/// Returns `null` when the payload does not carry a usable version, so callers
/// can hide the row rather than render an empty value.
String? parseDaemonVersion(Map<String, dynamic> payload) {
  final daemon = payload['daemon'];
  if (daemon is! Map) return null;

  final version = daemon['version']?.toString().trim();
  if (version == null || version.isEmpty) return null;
  return version;
}
