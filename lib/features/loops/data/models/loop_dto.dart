import '../../domain/loop_definition.dart';

/// Tolerant view of a loop catalog `last_run` block (`{id, status, created_at}`).
class LoopLastRun {
  final String? id;
  final String? status;
  final DateTime? createdAt;

  const LoopLastRun({this.id, this.status, this.createdAt});

  factory LoopLastRun.fromJson(Map<String, dynamic> json) {
    final rawCreatedAt = json['created_at'] ?? json['createdAt'];
    return LoopLastRun(
      id: _nonEmpty(json['id']?.toString() ?? json['run_id']?.toString()),
      status: _nonEmpty(json['status']?.toString()),
      createdAt: rawCreatedAt == null
          ? null
          : DateTime.tryParse(rawCreatedAt.toString()),
    );
  }
}

/// Tolerant view of a loop catalog `aggregate_30d` block.
class LoopRunAggregate {
  final int runs;
  final int succeeded;
  final int failed;

  const LoopRunAggregate({
    this.runs = 0,
    this.succeeded = 0,
    this.failed = 0,
  });

  factory LoopRunAggregate.fromJson(Map<String, dynamic> json) {
    return LoopRunAggregate(
      runs: _asInt(json['runs']) ?? 0,
      succeeded: _asInt(json['succeeded']) ?? 0,
      failed: _asInt(json['failed']) ?? 0,
    );
  }
}

String? _nonEmpty(String? value) =>
    (value == null || value.trim().isEmpty) ? null : value.trim();

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

double? _asDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim());
  return null;
}

Map<String, dynamic>? _asMap(dynamic value) =>
    value is Map ? Map<String, dynamic>.from(value) : null;

/// Data Transfer Object for serializing/deserializing CompozyOS Loop definitions.
///
/// Every CompozyOS 0.8.0 catalog field beyond name/description is optional;
/// parsing must never throw when a daemon omits one of them.
class LoopDto {
  final String name;
  final String description;
  final String? category;
  final Map<String, dynamic> contract;
  final Map<String, dynamic> inputs;

  /// `source` as reported by catalog (`{kind, layer}`) or detail (`"user"`).
  final String? source;

  /// Most recent run reported by the catalog, when present.
  final LoopLastRun? lastRun;

  /// 30-day success rate (0..1) reported by the catalog.
  final double? successRate30d;

  /// 30-day run counters reported by the catalog.
  final LoopRunAggregate? aggregate30d;

  /// Workspace that owns the loop. Catalog entries do not carry one today; the
  /// field is parsed defensively in case the daemon adds it.
  final String? workspaceId;

  const LoopDto({
    required this.name,
    required this.description,
    this.category,
    this.contract = const {},
    this.inputs = const {},
    this.source,
    this.lastRun,
    this.successRate30d,
    this.aggregate30d,
    this.workspaceId,
  });

  factory LoopDto.fromJson(Map<String, dynamic> json) {
    final name = json['name']?.toString() ?? 'Unnamed Loop';
    final description = json['description']?.toString() ?? '';

    // Category can be at top level or nested in 'catalog' map.
    final category = json['category']?.toString() ??
        (json['catalog'] is Map
            ? (json['catalog'] as Map)['category']?.toString()
            : null);

    // Detail responses nest the authored definition under 'definition'.
    final definition = _asMap(json['definition']);

    final contract = _asMap(json['contract']) ??
        _asMap(definition?['contract']) ??
        const <String, dynamic>{};

    final inputs = _asMap(json['inputs']) ??
        _asMap(definition?['inputs']) ??
        const <String, dynamic>{};

    final rawSource = json['source'];
    final source = rawSource is Map
        ? _nonEmpty(
            rawSource['kind']?.toString() ?? rawSource['layer']?.toString(),
          )
        : _nonEmpty(rawSource?.toString());

    final lastRun = _asMap(json['last_run'] ?? json['lastRun']);

    final rawAggregate = json['aggregate_30d'] ?? json['aggregate30d'];

    return LoopDto(
      name: name,
      description: description,
      category: category,
      contract: contract,
      inputs: inputs,
      source: source,
      lastRun: lastRun == null ? null : LoopLastRun.fromJson(lastRun),
      successRate30d:
          _asDouble(json['success_rate_30d'] ?? json['successRate30d']),
      aggregate30d: rawAggregate is Map
          ? LoopRunAggregate.fromJson(Map<String, dynamic>.from(rawAggregate))
          : null,
      workspaceId: _nonEmpty(
        json['workspace_id']?.toString() ?? json['workspaceId']?.toString(),
      ),
    );
  }

  /// Declared maximum iteration count, when the contract sets one.
  int? get iterationCap => _asInt(contract['iteration_cap']);

  /// Declared behavior when the iteration cap is reached.
  String? get onExhausted => _nonEmpty(contract['on_exhausted']?.toString());

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      if (category != null) 'category': category,
      'contract': contract,
      'inputs': inputs,
      if (source != null) 'source': source,
      if (lastRun != null)
        'last_run': {
          if (lastRun!.id != null) 'id': lastRun!.id,
          if (lastRun!.status != null) 'status': lastRun!.status,
          if (lastRun!.createdAt != null)
            'created_at': lastRun!.createdAt!.toIso8601String(),
        },
      if (successRate30d != null) 'success_rate_30d': successRate30d,
      if (aggregate30d != null)
        'aggregate_30d': {
          'runs': aggregate30d!.runs,
          'succeeded': aggregate30d!.succeeded,
          'failed': aggregate30d!.failed,
        },
      if (workspaceId != null) 'workspace_id': workspaceId,
    };
  }

  LoopDefinition toDomain() {
    return LoopDefinition(
      name: name,
      description: description,
      category: category,
      contract: contract,
      inputs: inputs,
      source: source,
      lastRunId: lastRun?.id,
      lastRunStatus: lastRun?.status,
      lastRunAt: lastRun?.createdAt,
      successRate30d: successRate30d,
      workspaceId: workspaceId,
    );
  }
}
