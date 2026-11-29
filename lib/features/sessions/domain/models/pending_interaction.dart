import 'package:flutter/foundation.dart';

/// Kinds of human-in-the-loop interaction the daemon reports on a session.
enum PendingInteractionKind { clarification, approval, unknown }

/// Typed view over `PendingInteractionPayload` from CompozyOS 0.8.0.
///
/// The payload is optional and its fields have shifted between daemon builds,
/// so parsing is intentionally lenient: a missing field degrades instead of
/// hiding the interaction.
@immutable
class PendingInteraction {
  /// Statuses that mean the interaction no longer blocks the human.
  static const Set<String> _resolvedStatuses = {
    'answered',
    'approved',
    'cancelled',
    'canceled',
    'closed',
    'completed',
    'consumed',
    'dismissed',
    'expired',
    'failed',
    'rejected',
    'resolved',
    'superseded',
  };

  final String id;
  final PendingInteractionKind kind;
  final String? title;
  final List<String> choices;
  final List<String> decisions;
  final String status;
  final DateTime? expiresAt;
  final String? sessionId;
  final String? providerRequestId;
  final String? turnId;

  const PendingInteraction({
    required this.id,
    required this.kind,
    this.title,
    this.choices = const [],
    this.decisions = const [],
    this.status = 'pending',
    this.expiresAt,
    this.sessionId,
    this.providerRequestId,
    this.turnId,
  });

  /// `true` when the interaction is still awaiting the human.
  ///
  /// An empty status is treated as pending: the daemon reported the
  /// interaction, so the safe interpretation is that it still needs an answer.
  bool get needsUser {
    final normalized = status.toLowerCase().replaceAll('_', '-').trim();
    if (normalized.isEmpty) return true;
    return !_resolvedStatuses.contains(normalized);
  }

  bool get isClarification => kind == PendingInteractionKind.clarification;
  bool get isApproval => kind == PendingInteractionKind.approval;

  /// Whether this interaction should light up the "Needs you" attention state.
  bool get isAttentionInteraction => needsUser && (isClarification || isApproval);

  factory PendingInteraction.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic value) {
      if (value is String && value.isNotEmpty) {
        return DateTime.tryParse(value);
      }
      return null;
    }

    List<String> parseList(dynamic value) {
      if (value is! List) return const [];
      return value
          .where((item) => item != null)
          .map((item) => item.toString())
          .where((item) => item.trim().isNotEmpty)
          .toList(growable: false);
    }

    final rawKind = json['kind']?.toString().toLowerCase().trim() ?? '';
    final kind = switch (rawKind) {
      'clarification' => PendingInteractionKind.clarification,
      'approval' => PendingInteractionKind.approval,
      _ => PendingInteractionKind.unknown,
    };

    final title = json['title']?.toString();

    return PendingInteraction(
      id: json['interaction_id']?.toString() ??
          json['interactionId']?.toString() ??
          '',
      kind: kind,
      title: (title == null || title.isEmpty) ? null : title,
      choices: parseList(json['choices']),
      decisions: parseList(json['decisions']),
      status: json['status']?.toString() ?? '',
      expiresAt: parseDate(json['expires_at'] ?? json['expiresAt']),
      sessionId: json['session_id']?.toString() ?? json['sessionId']?.toString(),
      providerRequestId: json['provider_request_id']?.toString() ??
          json['providerRequestId']?.toString(),
      turnId: json['turn_id']?.toString() ?? json['turnId']?.toString(),
    );
  }

  static List<PendingInteraction> listFromJson(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map(
          (item) => PendingInteraction.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .where((item) => item.id.isNotEmpty)
        .toList(growable: false);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PendingInteraction &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          kind == other.kind &&
          title == other.title &&
          listEquals(choices, other.choices) &&
          listEquals(decisions, other.decisions) &&
          status == other.status &&
          expiresAt == other.expiresAt &&
          sessionId == other.sessionId &&
          providerRequestId == other.providerRequestId &&
          turnId == other.turnId;

  @override
  int get hashCode => Object.hash(
        id,
        kind,
        title,
        Object.hashAll(choices),
        Object.hashAll(decisions),
        status,
        expiresAt,
        sessionId,
        providerRequestId,
        turnId,
      );

  @override
  String toString() =>
      'PendingInteraction(id: $id, kind: $kind, status: $status)';
}
