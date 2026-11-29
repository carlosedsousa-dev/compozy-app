import '../models/clarification.dart';
import '../models/session.dart';
import '../models/turn.dart';

/// Domain interface for managing CompozyOS sessions and transcripts.
abstract class SessionRepository {
  /// Fetches a list of sessions from CompozyOS daemon, optionally filtered by [state] and [limit].
  Future<List<Session>> getSessions({String? state, int? limit});

  /// Fetches a single session by its [sessionId].
  Future<Session> getSession(String sessionId);

  /// Fetches the conversation turn history for a given [sessionId], optionally constrained by [limit].
  Future<List<Turn>> getSessionHistory(String sessionId, {int? limit});

  /// Dispatches a prompt message to the session identified by [sessionId].
  ///
  /// [workspaceId] is the session's own workspace when the caller already
  /// knows it; it takes precedence over any workspace lookup.
  /// Throws [ArgumentError] if [message] is empty or whitespace-only.
  /// Throws [SessionBusyException] if daemon responds with 409 session busy.
  Future<void> sendPrompt(String sessionId, String message, {String? workspaceId});

  /// Submits a human-in-the-loop decision or permission approval/rejection for [sessionId].
  ///
  /// [workspaceId] is the session's own workspace when the caller already
  /// knows it; it takes precedence over any workspace lookup.
  Future<void> respondToApproval(
    String sessionId, {
    required bool approved,
    String? approvalId,
    String? workspaceId,
  });

  /// Fetches the pending clarification questions for [sessionId].
  ///
  /// [workspaceId] is the session's own workspace when the caller already
  /// knows it; it takes precedence over any workspace lookup.
  Future<List<Clarification>> fetchClarifications(
    String sessionId, {
    String? workspaceId,
  });

  /// Answers one pending clarification.
  ///
  /// Pass exactly one of [choiceIndex] (a zero-based index into the
  /// clarification's `choices`) or [text] (free-form answer); anything else
  /// throws [ArgumentError].
  Future<void> answerClarification(
    String sessionId,
    String requestId, {
    int? choiceIndex,
    String? text,
    String? workspaceId,
  });
}
