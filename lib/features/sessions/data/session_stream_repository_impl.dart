import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/sse_client.dart';
import '../domain/models/session_stream_event.dart';
import '../domain/repositories/session_stream_repository.dart';
import 'sources/session_remote_data_source.dart';

/// Riverpod provider for [SessionStreamRepository].
final sessionStreamRepositoryProvider = Provider<SessionStreamRepository>((ref) {
  final sseClient = ref.watch(sseClientProvider);
  final remoteDataSource = ref.watch(sessionRemoteDataSourceProvider);
  return SessionStreamRepositoryImpl(
    sseClient: sseClient,
    remoteDataSource: remoteDataSource,
  );
});

/// Riverpod stream provider for live session streaming by [sessionId].
final sessionStreamProvider =
    StreamProvider.autoDispose.family<SessionStreamEvent, String>((ref, sessionId) {
  final repository = ref.watch(sessionStreamRepositoryProvider);
  return repository.getSessionStream(sessionId);
});

/// Implementation of [SessionStreamRepository] backed by [SseClient].
class SessionStreamRepositoryImpl implements SessionStreamRepository {
  final SseClient sseClient;
  final SessionRemoteDataSource? remoteDataSource;
  final String? Function(String sessionId)? workspaceResolver;

  SessionStreamRepositoryImpl({
    required this.sseClient,
    this.remoteDataSource,
    this.workspaceResolver,
  });

  @override
  Stream<SessionStreamEvent> watchSessionStream(String sessionId) async* {
    // CompozyOS 0.8.0 only serves the session stream under its workspace.
    // The legacy global path always 404s, so it is never emitted.
    final wsId = await _resolveWorkspaceId(sessionId);
    final path = '/api/workspaces/$wsId/sessions/$sessionId/stream';

    yield* sseClient.subscribe(path).map((sseEvent) {
      return SessionStreamEvent.fromSseEvent(
        sseEvent,
        defaultSessionId: sessionId,
      );
    });
  }

  @override
  Stream<SessionStreamEvent> getSessionStream(String sessionId) =>
      watchSessionStream(sessionId);

  @override
  Stream<SessionStreamEvent> watchGlobalEvents() {
    return sseClient.subscribe('/events').map((sseEvent) {
      return SessionStreamEvent.fromSseEvent(sseEvent);
    });
  }

  Future<String> _resolveWorkspaceId(String sessionId) async {
    final resolved = workspaceResolver?.call(sessionId);
    if (resolved != null && resolved.trim().isNotEmpty) {
      return resolved.trim();
    }

    final remote = remoteDataSource;
    if (remote != null) {
      return remote.resolveWorkspaceId(sessionId);
    }

    throw SessionWorkspaceUnresolvedException(sessionId);
  }
}
