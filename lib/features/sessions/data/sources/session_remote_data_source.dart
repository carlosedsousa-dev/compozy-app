import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exceptions.dart';
import '../../../../core/network/compozy_api_client.dart';
import '../../domain/models/clarification.dart';
import '../models/session_dto.dart';
import '../models/turn_dto.dart';

/// Riverpod provider for [SessionRemoteDataSource].
final sessionRemoteDataSourceProvider = Provider<SessionRemoteDataSource>((ref) {
  final apiClient = ref.watch(compozyApiClientProvider);
  return SessionRemoteDataSourceImpl(apiClient: apiClient);
});

/// Thrown when the workspace that owns a session cannot be resolved.
///
/// Session-scoped daemon operations (stream, prompt, approve, history) only
/// exist under `/api/workspaces/{workspaceId}/sessions/{sessionId}/...` on
/// CompozyOS 0.8.0. Firing the legacy global path would always 404, so this
/// typed error is surfaced instead and can be rendered by the UI.
class SessionWorkspaceUnresolvedException implements Exception {
  final String sessionId;
  final Object? cause;

  const SessionWorkspaceUnresolvedException(this.sessionId, {this.cause});

  @override
  String toString() {
    final suffix = cause == null ? '' : ' ($cause)';
    return 'Could not resolve the workspace for session $sessionId$suffix. '
        'Refresh the sessions list and try again.';
  }
}

/// Remote data source contract for sessions and transcript communication.
abstract class SessionRemoteDataSource {
  Future<List<SessionDto>> getSessions({String? state, int? limit});
  Future<SessionDto> getSession(String sessionId);
  Future<List<TurnDto>> getSessionHistory(String sessionId, {int? limit});

  /// Resolves the workspace that owns [sessionId].
  ///
  /// Resolution order:
  /// 1. [workspaceId] supplied by the caller (the session's own `workspace_id`).
  /// 2. The session -> workspace map learned from previous session payloads.
  /// 3. A lookup against `GET /api/sessions?all_workspaces=true` for the id.
  ///
  /// Throws [SessionWorkspaceUnresolvedException] when no workspace is found.
  Future<String> resolveWorkspaceId(String sessionId, {String? workspaceId});

  Future<void> sendPrompt(String sessionId, String message, {String? workspaceId});
  Future<void> respondToApproval(
    String sessionId, {
    required bool approved,
    String? approvalId,
    String? workspaceId,
  });

  /// Fetches the questions the daemon is waiting on for [sessionId].
  ///
  /// Always workspace-scoped; see [resolveWorkspaceId] for the resolution order.
  Future<List<Clarification>> fetchClarifications(
    String sessionId, {
    String? workspaceId,
  });

  /// Answers one pending clarification.
  ///
  /// [choiceIndex], [text], or both must be supplied. Always workspace-scoped;
  /// never posts to a global session path.
  Future<void> answerClarification(
    String sessionId,
    String requestId, {
    int? choiceIndex,
    String? text,
    String? workspaceId,
  });
}

/// Implementation of [SessionRemoteDataSource] using [CompozyApiClient].
class SessionRemoteDataSourceImpl implements SessionRemoteDataSource {
  final CompozyApiClient apiClient;
  final Map<String, String> _workspaceBySessionId = {};

  SessionRemoteDataSourceImpl({required this.apiClient});

  static String? _nonEmpty(String? value) =>
      (value == null || value.trim().isEmpty) ? null : value.trim();

  @override
  Future<List<SessionDto>> getSessions({String? state, int? limit}) async {
    final queryParams = <String, dynamic>{
      'all_workspaces': 'true',
    };
    if (state != null) {
      queryParams['state'] = state;
    }
    if (limit != null) {
      queryParams['limit'] = limit.toString();
    }

    final response = await apiClient.get(
      '/api/sessions',
      queryParameters: queryParams,
    );

    final rawList =
        response['sessions'] ?? response['data'] ?? response['items'];
    if (rawList is List) {
      final list = rawList
          .whereType<Map>()
          .map((item) => SessionDto.fromJson(Map<String, dynamic>.from(item)))
          .toList();
      _cacheWorkspaces(list);
      return list;
    }

    return const [];
  }

  @override
  Future<SessionDto> getSession(String sessionId) async {
    final wsId = await resolveWorkspaceId(sessionId);
    final response = await apiClient.get(
      '/api/workspaces/$wsId/sessions/$sessionId',
    );

    final rawSession = response['session'] ?? response;
    if (rawSession is Map) {
      final sessionJson = Map<String, dynamic>.from(rawSession);
      // The daemon reports `computer_id` next to the session envelope.
      final envelopeComputerId = response['computer_id'];
      if (sessionJson['computer_id'] == null && envelopeComputerId != null) {
        sessionJson['computer_id'] = envelopeComputerId;
      }
      final dto = SessionDto.fromJson(sessionJson);
      _cacheWorkspaces([dto]);
      return dto;
    }

    throw FormatException('Unexpected response format for session $sessionId');
  }

  @override
  Future<List<TurnDto>> getSessionHistory(String sessionId, {int? limit}) async {
    Map<String, dynamic>? queryParams;
    if (limit != null) {
      queryParams = {'limit': limit.toString()};
    }

    final wsId = await resolveWorkspaceId(sessionId);
    final response = await apiClient.get(
      '/api/workspaces/$wsId/sessions/$sessionId/history',
      queryParameters: queryParams,
    );

    final rawList = response['history'] ??
        response['turns'] ??
        response['data'] ??
        response['events'];

    if (rawList is List) {
      return rawList
          .whereType<Map>()
          .map((item) => TurnDto.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }

    return const [];
  }

  @override
  Future<String> resolveWorkspaceId(String sessionId, {String? workspaceId}) async {
    final explicit = _nonEmpty(workspaceId);
    if (explicit != null) {
      _workspaceBySessionId[sessionId] = explicit;
      return explicit;
    }

    final cached = _nonEmpty(_workspaceBySessionId[sessionId]);
    if (cached != null) return cached;

    try {
      await getSessions();
    } on CompozyAuthException {
      // Authentication/authorization problems are not workspace resolution
      // failures; keep the distinct typed error so the UI can name the cause.
      rethrow;
    } catch (error) {
      throw SessionWorkspaceUnresolvedException(sessionId, cause: error);
    }

    final found = _nonEmpty(_workspaceBySessionId[sessionId]);
    if (found != null) return found;

    throw SessionWorkspaceUnresolvedException(sessionId);
  }

  @override
  Future<void> sendPrompt(
    String sessionId,
    String message, {
    String? workspaceId,
  }) async {
    if (message.trim().isEmpty) {
      throw ArgumentError('Prompt message cannot be empty or whitespace only');
    }

    final wsId = await resolveWorkspaceId(sessionId, workspaceId: workspaceId);
    final idKey = 'prompt_${DateTime.now().microsecondsSinceEpoch}';
    await apiClient.post(
      '/api/workspaces/$wsId/sessions/$sessionId/prompt',
      data: {
        'prompt': message,
        'message': message,
        'idempotency_key': idKey,
        'message_id': 'msg_$idKey',
      },
    );
  }

  @override
  Future<void> respondToApproval(
    String sessionId, {
    required bool approved,
    String? approvalId,
    String? workspaceId,
  }) async {
    final wsId = await resolveWorkspaceId(sessionId, workspaceId: workspaceId);
    final payload = <String, dynamic>{
      'approved': approved,
      'decision': approved ? 'approve' : 'reject',
      'approval_id': ?approvalId,
    };

    await apiClient.post(
      '/api/workspaces/$wsId/sessions/$sessionId/approve',
      data: payload,
    );
  }

  @override
  Future<List<Clarification>> fetchClarifications(
    String sessionId, {
    String? workspaceId,
  }) async {
    final wsId = await resolveWorkspaceId(sessionId, workspaceId: workspaceId);
    final response = await apiClient.get(
      _clarificationsPath(wsId, sessionId),
    );

    final raw = response['clarifications'] ?? response['data'];
    return Clarification.listFromJson(raw);
  }

  @override
  Future<void> answerClarification(
    String sessionId,
    String requestId, {
    int? choiceIndex,
    String? text,
    String? workspaceId,
  }) async {
    final trimmedText = text?.trim();
    final hasText = trimmedText != null && trimmedText.isNotEmpty;
    if (choiceIndex == null && !hasText) {
      throw ArgumentError(
        'Provide a choiceIndex or a non-empty text answer',
      );
    }
    if (requestId.trim().isEmpty) {
      throw ArgumentError('Clarification requestId cannot be empty');
    }

    final wsId = await resolveWorkspaceId(sessionId, workspaceId: workspaceId);
    final encodedRequestId = Uri.encodeComponent(requestId);

    await apiClient.post(
      '${_clarificationsPath(wsId, sessionId)}/$encodedRequestId/answer',
      // The daemon accepts both fields: a chosen option plus a free-text note.
      data: <String, dynamic>{
        'choice_index': ?choiceIndex,
        if (hasText) 'text': trimmedText,
      },
    );
  }

  String _clarificationsPath(String workspaceId, String sessionId) =>
      '/api/workspaces/$workspaceId/sessions/$sessionId/clarifications';

  void _cacheWorkspaces(Iterable<SessionDto> sessions) {
    for (final dto in sessions) {
      final wsId = _nonEmpty(dto.workspaceId);
      if (wsId != null) {
        _workspaceBySessionId[dto.id] = wsId;
      }
    }
  }
}
