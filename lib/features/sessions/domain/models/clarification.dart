import 'package:flutter/foundation.dart';

/// A pending question the daemon is waiting on the human to answer.
///
/// Mirrors `ClarificationPendingPayload` from CompozyOS 0.8.0. Only
/// [requestId] is required to act on it; every other field is parsed
/// tolerantly so an incomplete payload never hides the question.
@immutable
class Clarification {
  final String requestId;
  final String sessionId;
  final String agentName;
  final String question;

  /// Selectable answers offered by the agent. Empty means free text only.
  final List<String> choices;
  final DateTime? askedAt;

  /// `null` when the daemon reports no deadline (the schema allows null).
  final DateTime? deadline;

  const Clarification({
    required this.requestId,
    required this.sessionId,
    required this.agentName,
    required this.question,
    this.choices = const [],
    this.askedAt,
    this.deadline,
  });

  /// Whether the question can still be answered at [now].
  bool isExpiredAt(DateTime now) {
    final value = deadline;
    return value != null && !value.isAfter(now);
  }

  bool get hasChoices => choices.isNotEmpty;

  factory Clarification.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic value) {
      if (value is String && value.isNotEmpty) {
        return DateTime.tryParse(value);
      }
      return null;
    }

    List<String> parseChoices(dynamic value) {
      if (value is! List) return const [];
      return value
          .where((item) => item != null)
          .map((item) => item.toString())
          .where((item) => item.trim().isNotEmpty)
          .toList(growable: false);
    }

    return Clarification(
      requestId:
          json['request_id']?.toString() ?? json['requestId']?.toString() ?? '',
      sessionId:
          json['session_id']?.toString() ?? json['sessionId']?.toString() ?? '',
      agentName: json['agent_name']?.toString() ??
          json['agentName']?.toString() ??
          json['agent']?.toString() ??
          '',
      question: json['question']?.toString() ?? '',
      choices: parseChoices(json['choices']),
      askedAt: parseDate(json['asked_at'] ?? json['askedAt']),
      deadline: parseDate(json['deadline']),
    );
  }

  /// Parses the `{clarifications: [...]}` array, dropping unusable entries.
  static List<Clarification> listFromJson(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((item) => Clarification.fromJson(Map<String, dynamic>.from(item)))
        .where((item) => item.requestId.isNotEmpty && item.question.isNotEmpty)
        .toList(growable: false);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Clarification &&
          runtimeType == other.runtimeType &&
          requestId == other.requestId &&
          sessionId == other.sessionId &&
          agentName == other.agentName &&
          question == other.question &&
          listEquals(choices, other.choices) &&
          askedAt == other.askedAt &&
          deadline == other.deadline;

  @override
  int get hashCode => Object.hash(
        requestId,
        sessionId,
        agentName,
        question,
        Object.hashAll(choices),
        askedAt,
        deadline,
      );

  @override
  String toString() => 'Clarification(requestId: $requestId, '
      'agent: $agentName, question: $question, choices: $choices)';
}
