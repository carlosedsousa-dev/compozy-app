import 'package:flutter/foundation.dart';

/// Canonical outcomes a CompozyOS loop run can report.
///
/// `exhausted` and `stalled` are first-class terminal outcomes on CompozyOS
/// 0.8.0 (see `contract.iteration_cap` / `contract.on_exhausted`); they must not
/// be folded into an "unknown" bucket by the UI.
enum LoopRunOutcome {
  queued('queued'),
  running('running'),
  done('done'),
  failed('failed'),
  blocked('blocked'),
  exhausted('exhausted'),
  stalled('stalled'),
  cancelled('cancelled'),
  noOp('no-op'),
  unknown('unknown');

  const LoopRunOutcome(this.label);

  /// Human-facing label that mirrors the daemon's wire status.
  final String label;

  /// Parses a daemon status tolerantly (case, spaces, `_` vs `-`).
  static LoopRunOutcome fromWire(String? status) {
    final normalized = (status ?? '')
        .trim()
        .toLowerCase()
        .replaceAll('_', '-')
        .replaceAll(' ', '-');

    switch (normalized) {
      case 'queued':
      case 'pending':
        return LoopRunOutcome.queued;
      case 'running':
      case 'in-progress':
      case 'inprogress':
        return LoopRunOutcome.running;
      case 'done':
      case 'succeeded':
      case 'success':
      case 'completed':
        return LoopRunOutcome.done;
      case 'failed':
      case 'error':
        return LoopRunOutcome.failed;
      case 'blocked':
        return LoopRunOutcome.blocked;
      case 'exhausted':
        return LoopRunOutcome.exhausted;
      case 'stalled':
        return LoopRunOutcome.stalled;
      case 'cancelled':
      case 'canceled':
        return LoopRunOutcome.cancelled;
      case 'no-op':
      case 'noop':
        return LoopRunOutcome.noOp;
      default:
        return LoopRunOutcome.unknown;
    }
  }

  /// Whether the run will not progress any further.
  bool get isTerminal =>
      this == LoopRunOutcome.done ||
      this == LoopRunOutcome.failed ||
      this == LoopRunOutcome.blocked ||
      this == LoopRunOutcome.exhausted ||
      this == LoopRunOutcome.stalled ||
      this == LoopRunOutcome.cancelled ||
      this == LoopRunOutcome.noOp;
}

/// Domain entity representing the result of triggering a CompozyOS Loop run.
@immutable
class LoopRunResult {
  final String runId;
  final String status;
  final String? loopName;

  /// Iteration cap declared by the loop contract, when the daemon includes it.
  final int? iterationCap;

  /// Behavior declared for an exhausted run (`halt`, `continue`, ...).
  final String? onExhausted;

  final Map<String, dynamic> raw;

  const LoopRunResult({
    required this.runId,
    required this.status,
    this.loopName,
    this.iterationCap,
    this.onExhausted,
    this.raw = const {},
  });

  factory LoopRunResult.fromJson(Map<String, dynamic> json) {
    String runId = '';
    String status = 'queued';
    String? loopName;

    Map<String, dynamic>? asMap(dynamic value) =>
        value is Map ? Map<String, dynamic>.from(value) : null;

    int? asInt(dynamic value) {
      if (value is int) return value;
      if (value is num) return value.toInt();
      if (value is String) return int.tryParse(value.trim());
      return null;
    }

    final runMap = asMap(json['run']);
    final container = runMap ?? json;

    runId = container['id']?.toString() ??
        container['run_id']?.toString() ??
        container['runId']?.toString() ??
        '';
    status = container['status']?.toString() ?? status;
    loopName = container['loop_name']?.toString() ??
        container['name']?.toString();

    final contract = asMap(container['contract']) ?? asMap(json['contract']);
    final iterationCap = asInt(container['iteration_cap']) ??
        asInt(contract?['iteration_cap']);
    final onExhausted =
        container['on_exhausted']?.toString() ?? contract?['on_exhausted']?.toString();

    return LoopRunResult(
      runId: runId,
      status: status,
      loopName: loopName,
      iterationCap: iterationCap,
      onExhausted: onExhausted,
      raw: json,
    );
  }

  /// Semantic outcome derived from the daemon [status].
  LoopRunOutcome get outcome => LoopRunOutcome.fromWire(status);

  /// Status text for display: canonical for known outcomes, otherwise the raw
  /// daemon status (never a bare "unknown" placeholder).
  String get displayStatus {
    if (outcome != LoopRunOutcome.unknown) return outcome.label;
    final raw = status.trim();
    return raw.isEmpty ? 'unknown' : raw;
  }

  Map<String, dynamic> toJson() => {
        'run_id': runId,
        'status': status,
        if (loopName != null) 'loop_name': loopName,
        if (iterationCap != null) 'iteration_cap': iterationCap,
        if (onExhausted != null) 'on_exhausted': onExhausted,
        'raw': raw,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LoopRunResult &&
          runtimeType == other.runtimeType &&
          runId == other.runId &&
          status == other.status &&
          loopName == other.loopName &&
          iterationCap == other.iterationCap &&
          onExhausted == other.onExhausted;

  @override
  int get hashCode =>
      runId.hashCode ^
      status.hashCode ^
      loopName.hashCode ^
      iterationCap.hashCode ^
      onExhausted.hashCode;

  @override
  String toString() =>
      'LoopRunResult(runId: $runId, status: $status, loopName: $loopName, '
      'iterationCap: $iterationCap)';
}
