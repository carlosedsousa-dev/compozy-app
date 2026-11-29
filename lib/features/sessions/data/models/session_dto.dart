import '../../domain/models/session.dart';

/// Data Transfer Object for serializing/deserializing CompozyOS sessions.
class SessionDto {
  final String id;
  final String name;
  final String agent;
  final String state;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? workspaceId;

  /// Computer (daemon host) that owns the session, when the daemon reports it.
  ///
  /// Data tolerance only: this app never renders a computer picker; it parses
  /// and exposes the value so callers can tell which host a session lives on.
  final String? computerId;

  const SessionDto({
    required this.id,
    required this.name,
    required this.agent,
    required this.state,
    required this.createdAt,
    required this.updatedAt,
    this.workspaceId,
    this.computerId,
  });

  factory SessionDto.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic value) {
      if (value is String && value.isNotEmpty) {
        return DateTime.tryParse(value) ?? DateTime.fromMillisecondsSinceEpoch(0);
      }
      return DateTime.fromMillisecondsSinceEpoch(0);
    }

    final id = json['id']?.toString() ?? '';
    final name = json['name']?.toString() ?? 'Untitled Session';
    final agent = json['agent']?.toString() ??
        json['agent_name']?.toString() ??
        'general';
    final state = json['state']?.toString() ?? 'idle';
    final workspaceId = json['workspace_id']?.toString() ??
        json['workspaceId']?.toString();
    final computerId = json['computer_id']?.toString() ??
        json['computerId']?.toString();

    final createdAt = parseDate(json['createdAt'] ?? json['created_at']);
    final updatedAt = parseDate(
      json['updatedAt'] ??
          json['updated_at'] ??
          json['createdAt'] ??
          json['created_at'],
    );

    return SessionDto(
      id: id,
      name: name,
      agent: agent,
      state: state,
      createdAt: createdAt,
      updatedAt: updatedAt,
      workspaceId: workspaceId,
      computerId: computerId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'agent': agent,
      'state': state,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      if (workspaceId != null) 'workspace_id': workspaceId,
      if (computerId != null) 'computer_id': computerId,
    };
  }

  Session toDomain() {
    return Session(
      id: id,
      name: name,
      agent: agent,
      state: state,
      createdAt: createdAt,
      updatedAt: updatedAt,
      workspaceId: workspaceId,
    );
  }
}
