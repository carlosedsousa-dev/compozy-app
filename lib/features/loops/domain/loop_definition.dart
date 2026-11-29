import 'package:flutter/foundation.dart';

/// Domain entity representing a CompozyOS Loop definition.
@immutable
class LoopDefinition {
  final String name;
  final String description;
  final String? category;
  final Map<String, dynamic> contract;
  final Map<String, dynamic> inputs;

  /// Where the loop came from (`user`, `builtin`, ...), when reported.
  final String? source;

  /// Identifier of the most recent run, when the catalog reports one.
  final String? lastRunId;

  /// Raw status of the most recent run (`done`, `exhausted`, `stalled`, ...).
  final String? lastRunStatus;

  /// Timestamp of the most recent run, when reported.
  final DateTime? lastRunAt;

  /// 30-day success rate (0..1), when reported.
  final double? successRate30d;

  /// Workspace that owns the loop, when reported.
  final String? workspaceId;

  const LoopDefinition({
    required this.name,
    required this.description,
    this.category,
    this.contract = const {},
    this.inputs = const {},
    this.source,
    this.lastRunId,
    this.lastRunStatus,
    this.lastRunAt,
    this.successRate30d,
    this.workspaceId,
  });

  /// Convenient display category defaulting to 'General' when null.
  String get categoryDisplay => category ?? 'General';

  /// Contract goal if defined.
  String get goal => (contract['goal']?.toString()) ?? '';

  /// Contract definition of done if defined.
  String get definitionOfDone =>
      (contract['definition_of_done']?.toString()) ??
      (contract['definitionOfDone']?.toString()) ??
      '';

  /// Declared maximum iteration count, when the contract sets one.
  int? get iterationCap {
    final value = contract['iteration_cap'];
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim());
    return null;
  }

  /// Declared behavior when the iteration cap is reached (`halt`, ...).
  String? get onExhausted {
    final value = contract['on_exhausted']?.toString();
    return (value == null || value.trim().isEmpty) ? null : value.trim();
  }

  LoopDefinition copyWith({
    String? name,
    String? description,
    String? category,
    Map<String, dynamic>? contract,
    Map<String, dynamic>? inputs,
    String? source,
    String? lastRunId,
    String? lastRunStatus,
    DateTime? lastRunAt,
    double? successRate30d,
    String? workspaceId,
  }) {
    return LoopDefinition(
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      contract: contract ?? this.contract,
      inputs: inputs ?? this.inputs,
      source: source ?? this.source,
      lastRunId: lastRunId ?? this.lastRunId,
      lastRunStatus: lastRunStatus ?? this.lastRunStatus,
      lastRunAt: lastRunAt ?? this.lastRunAt,
      successRate30d: successRate30d ?? this.successRate30d,
      workspaceId: workspaceId ?? this.workspaceId,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LoopDefinition &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          description == other.description &&
          category == other.category &&
          mapEquals(contract, other.contract) &&
          mapEquals(inputs, other.inputs) &&
          source == other.source &&
          lastRunId == other.lastRunId &&
          lastRunStatus == other.lastRunStatus &&
          lastRunAt == other.lastRunAt &&
          successRate30d == other.successRate30d &&
          workspaceId == other.workspaceId;

  @override
  int get hashCode =>
      name.hashCode ^
      description.hashCode ^
      category.hashCode ^
      contract.length.hashCode ^
      inputs.length.hashCode ^
      source.hashCode ^
      lastRunId.hashCode ^
      lastRunStatus.hashCode ^
      lastRunAt.hashCode ^
      successRate30d.hashCode ^
      workspaceId.hashCode;

  @override
  String toString() {
    return 'LoopDefinition(name: $name, category: $category, description: $description, contract: $contract, inputs: $inputs)';
  }
}
