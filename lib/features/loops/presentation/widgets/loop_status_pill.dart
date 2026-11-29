import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/compozy_theme.dart';
import '../../domain/loop_run_result.dart';

/// Color token for a loop run outcome.
///
/// Exhausted and stalled get their own tones so neither falls back to the
/// neutral "unknown" styling.
Color loopOutcomeColor(BuildContext context, LoopRunOutcome outcome) {
  final palette = context.palette;
  switch (outcome) {
    case LoopRunOutcome.exhausted:
      return palette.warning;
    case LoopRunOutcome.stalled:
      return palette.accent;
    case LoopRunOutcome.done:
      return palette.success;
    case LoopRunOutcome.failed:
    case LoopRunOutcome.blocked:
      return palette.danger;
    case LoopRunOutcome.queued:
    case LoopRunOutcome.running:
      return palette.info;
    case LoopRunOutcome.cancelled:
    case LoopRunOutcome.noOp:
    case LoopRunOutcome.unknown:
      return palette.muted;
  }
}

/// Icon representing a loop run outcome.
IconData loopOutcomeIcon(LoopRunOutcome outcome) {
  switch (outcome) {
    case LoopRunOutcome.exhausted:
      return Icons.hourglass_disabled;
    case LoopRunOutcome.stalled:
      return Icons.pause_circle_outline;
    case LoopRunOutcome.done:
      return Icons.check_circle_outline;
    case LoopRunOutcome.failed:
    case LoopRunOutcome.blocked:
      return Icons.error_outline;
    case LoopRunOutcome.queued:
    case LoopRunOutcome.running:
      return Icons.sync;
    case LoopRunOutcome.cancelled:
    case LoopRunOutcome.noOp:
    case LoopRunOutcome.unknown:
      return Icons.circle_outlined;
  }
}

/// Compact pill rendering a loop run status with outcome-specific colour.
///
/// Used by the catalog card, the details sheet and the run sheet result so a
/// raw daemon status never renders as a generic "unknown" label.
class LoopStatusPill extends StatelessWidget {
  final String status;
  final String? loopName;
  final String keyPrefix;

  const LoopStatusPill({
    super.key,
    required this.status,
    this.loopName,
    this.keyPrefix = 'loop_status_pill',
  });

  @override
  Widget build(BuildContext context) {
    final outcome = LoopRunOutcome.fromWire(status);
    final color = loopOutcomeColor(context, outcome);
    final label = outcome == LoopRunOutcome.unknown ? status.trim() : outcome.label;

    return Container(
      key: loopName == null ? null : Key('${keyPrefix}_$loopName'),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: CompozyRadius.pill,
        border: Border.all(color: color.withValues(alpha: 0.35), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(loopOutcomeIcon(outcome), size: 10, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
