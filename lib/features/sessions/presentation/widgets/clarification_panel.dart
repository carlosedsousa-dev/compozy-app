import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings.dart';
import '../../../../core/theme/compozy_theme.dart';
import '../../domain/models/clarification.dart';
import 'clarification_card.dart';

/// Docked strip of pending agent questions, shown above the prompt input.
///
/// Pinned instead of inline in the transcript so a question is visible the
/// moment the session opens and stays reachable while the transcript scrolls.
/// Multiple questions scroll inside a bounded height so the composer is never
/// pushed off screen.
class ClarificationsPanel extends StatelessWidget {
  final List<Clarification> clarifications;
  final Set<String> submittingRequestIds;
  final Map<String, String> errorsByRequestId;
  final void Function(
    Clarification clarification, {
    int? choiceIndex,
    String? text,
  }) onAnswer;

  const ClarificationsPanel({
    super.key,
    required this.clarifications,
    required this.onAnswer,
    this.submittingRequestIds = const {},
    this.errorsByRequestId = const {},
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final strings = context.strings;
    if (clarifications.isEmpty) return const SizedBox.shrink();

    // Keep the composer and the transcript usable when the keyboard is open:
    // the panel shrinks with the visible viewport and scrolls internally.
    final media = MediaQuery.of(context);
    final availableHeight = media.size.height - media.viewInsets.bottom;
    final maxHeight = (availableHeight * 0.45).clamp(180.0, 440.0);

    return Container(
      key: const Key('clarifications_panel'),
      width: double.infinity,
      decoration: BoxDecoration(
        color: palette.desk,
        border: Border(
          top: BorderSide(color: palette.line, width: 1),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: palette.accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  strings.clarificationPanelTitle,
                  style: TextStyle(
                    color: palette.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.1,
                  ),
                ),
              ),
              if (clarifications.length > 1)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: palette.surface2,
                    borderRadius: CompozyRadius.pill,
                    border: Border.all(color: palette.line, width: 1),
                  ),
                  child: Text(
                    strings.clarificationPanelCount(clarifications.length),
                    style: TextStyle(
                      color: palette.muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: SingleChildScrollView(
              key: const Key('clarifications_panel_scroll'),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var index = 0;
                      index < clarifications.length;
                      index++) ...[
                    if (index > 0) const SizedBox(height: 10),
                    ClarificationCard(
                      clarification: clarifications[index],
                      isSubmitting: submittingRequestIds
                          .contains(clarifications[index].requestId),
                      errorMessage:
                          errorsByRequestId[clarifications[index].requestId],
                      onSubmit: ({int? choiceIndex, String? text}) {
                        onAnswer(
                          clarifications[index],
                          choiceIndex: choiceIndex,
                          text: text,
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
