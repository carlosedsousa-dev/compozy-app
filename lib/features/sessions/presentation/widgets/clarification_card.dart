import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings.dart';
import '../../../../core/presentation/compozy_feedback.dart';
import '../../../../core/theme/compozy_theme.dart';
import '../../domain/models/clarification.dart';
import 'session_badges.dart';

/// One pending agent question rendered as an actionable card.
///
/// Layout mirrors [ApprovalCard]: attention border, agent identity, the
/// question, selectable choices (or free text), an inline failure surface and
/// a single inverted monochrome submit pill. Expired questions stay visible
/// but every control is disabled and the deadline is labelled.
class ClarificationCard extends StatefulWidget {
  final Clarification clarification;
  final bool isSubmitting;
  final String? errorMessage;

  /// Called with exactly one of [choiceIndex] or [text].
  final void Function({int? choiceIndex, String? text})? onSubmit;

  /// Injectable clock so tests can pin "expired" without waiting.
  final DateTime Function() now;

  const ClarificationCard({
    super.key,
    required this.clarification,
    this.isSubmitting = false,
    this.errorMessage,
    this.onSubmit,
    this.now = DateTime.now,
  });

  @override
  State<ClarificationCard> createState() => _ClarificationCardState();
}

class _ClarificationCardState extends State<ClarificationCard> {
  late final TextEditingController _textController;
  int? _selectedChoice;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  bool get _isExpired => widget.clarification.isExpiredAt(widget.now());

  bool get _isLocked => _isExpired || widget.isSubmitting;

  bool get _canSubmit {
    if (_isLocked) return false;
    return _selectedChoice != null || _textController.text.trim().isNotEmpty;
  }

  void _selectChoice(int index) {
    if (_isLocked) return;
    compozyHaptic();
    setState(() {
      _selectedChoice = index;
      // A typed answer and a choice are mutually exclusive on the wire.
      _textController.clear();
    });
  }

  void _onTextChanged(String value) {
    final hasText = value.trim().isNotEmpty;
    setState(() {
      if (hasText) _selectedChoice = null;
    });
  }

  void _submit() {
    if (!_canSubmit) return;
    compozyHaptic();
    final text = _textController.text.trim();
    if (text.isNotEmpty) {
      widget.onSubmit?.call(text: text);
    } else if (_selectedChoice != null) {
      widget.onSubmit?.call(choiceIndex: _selectedChoice);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final strings = context.strings;
    final clarification = widget.clarification;
    final expired = _isExpired;

    return Container(
      key: Key('clarification_card_${clarification.requestId}'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: CompozyRadius.card,
        border: Border.all(
          color: expired
              ? palette.lineStrong
              : palette.accent.withValues(alpha: 0.30),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(context, palette, strings, expired),
          const SizedBox(height: 10),
          Text(
            clarification.question,
            key: Key('clarification_question_${clarification.requestId}'),
            style: TextStyle(
              color: palette.fgStrong,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.45,
            ),
          ),
          if (clarification.hasChoices) ...[
            const SizedBox(height: 12),
            _buildChoices(context, palette),
          ] else ...[
            const SizedBox(height: 12),
            _buildTextField(
              palette,
              hint: strings.clarificationAnswerHint,
              enabled: !_isLocked,
            ),
          ],
          if (widget.errorMessage != null) ...[
            const SizedBox(height: 10),
            _buildError(palette, widget.errorMessage!),
          ],
          if (expired) ...[
            const SizedBox(height: 10),
            _buildExpiredNotice(palette, strings),
          ],
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: _buildSubmitButton(context, palette, strings),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    CompozyPalette palette,
    AppStrings strings,
    bool expired,
  ) {
    final clarification = widget.clarification;
    final agent = clarification.agentName.trim();
    final label = agent.isEmpty
        ? strings.clarificationQuestionTitle
        : strings.clarificationFromAgent(agent);

    return Row(
      children: [
        if (agent.isNotEmpty) ...[
          AgentAvatar(agent: agent, size: 22),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: palette.muted,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        _buildDeadlineChip(context, palette, strings, expired),
      ],
    );
  }

  Widget _buildDeadlineChip(
    BuildContext context,
    CompozyPalette palette,
    AppStrings strings,
    bool expired,
  ) {
    final deadline = widget.clarification.deadline;
    final color = expired ? palette.danger : palette.muted;
    final label = expired
        ? strings.clarificationExpiredLabel
        : deadline == null
            ? strings.clarificationNoDeadline
            : strings.clarificationDeadline(_formatDeadline(context, deadline));

    return Container(
      key: Key('clarification_deadline_${widget.clarification.requestId}'),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: expired
            ? palette.danger.withValues(alpha: 0.12)
            : palette.surface2,
        borderRadius: CompozyRadius.pill,
        border: Border.all(
          color: expired
              ? palette.danger.withValues(alpha: 0.35)
              : palette.line,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            expired ? Icons.timer_off_outlined : Icons.schedule,
            size: 12,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDeadline(BuildContext context, DateTime deadline) {
    final local = deadline.toLocal();
    final now = widget.now();
    final localizations = MaterialLocalizations.of(context);
    final time = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(local),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    final sameDay = local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;
    final when = sameDay ? time : '${localizations.formatMediumDate(local)} $time';
    return when;
  }

  Widget _buildChoices(BuildContext context, CompozyPalette palette) {
    final choices = widget.clarification.choices;
    return Column(
      children: [
        for (var index = 0; index < choices.length; index++) ...[
          if (index > 0) const SizedBox(height: 8),
          _buildChoiceRow(context, palette, index, choices[index]),
        ],
      ],
    );
  }

  Widget _buildChoiceRow(
    BuildContext context,
    CompozyPalette palette,
    int index,
    String label,
  ) {
    final selected = _selectedChoice == index;
    final enabled = !_isLocked;

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: Key(
            'clarification_choice_${widget.clarification.requestId}_$index',
          ),
          borderRadius: CompozyRadius.input,
          onTap: enabled ? () => _selectChoice(index) : null,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? palette.surface2 : Colors.transparent,
              borderRadius: CompozyRadius.input,
              border: Border.all(
                color: selected ? palette.lineStrong : palette.line,
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: selected ? palette.primary : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? palette.primary : palette.lineStrong,
                      width: 1,
                    ),
                  ),
                  child: selected
                      ? Icon(
                          Icons.check,
                          size: 11,
                          color: palette.primaryInk,
                        )
                      : null,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: enabled ? palette.fg : palette.subtle,
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    CompozyPalette palette, {
    required String hint,
    required bool enabled,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: palette.desk,
        borderRadius: CompozyRadius.input,
        border: Border.all(
          color: enabled ? palette.line : palette.lineSoft,
          width: 1,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: TextField(
        key: Key('clarification_text_field_${widget.clarification.requestId}'),
        controller: _textController,
        enabled: enabled,
        minLines: 1,
        maxLines: 3,
        textInputAction: TextInputAction.send,
        onChanged: _onTextChanged,
        onSubmitted: (_) => _submit(),
        style: TextStyle(color: palette.fg, fontSize: 13),
        cursorColor: palette.fgStrong,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: palette.subtle, fontSize: 13),
          border: InputBorder.none,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
        ),
      ),
    );
  }

  Widget _buildError(CompozyPalette palette, String message) {
    return Container(
      key: Key('clarification_error_${widget.clarification.requestId}'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: palette.danger.withValues(alpha: 0.12),
        borderRadius: CompozyRadius.input,
        border: Border.all(
          color: palette.danger.withValues(alpha: 0.35),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, size: 14, color: palette.danger),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: palette.danger,
                fontSize: 12,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpiredNotice(CompozyPalette palette, AppStrings strings) {
    return Row(
      key: Key(
        'clarification_expired_message_${widget.clarification.requestId}',
      ),
      children: [
        Icon(Icons.timer_off_outlined, size: 13, color: palette.muted),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            strings.clarificationExpiredBody,
            style: TextStyle(
              color: palette.muted,
              fontSize: 12,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton(
    BuildContext context,
    CompozyPalette palette,
    AppStrings strings,
  ) {
    final enabled = _canSubmit;
    final agent = widget.clarification.agentName.trim();
    final isBusy = widget.isSubmitting;
    final background = isBusy
        ? palette.primary
        : (enabled ? palette.primary : palette.surface2);
    final foreground = isBusy
        ? palette.primaryInk
        : (enabled ? palette.primaryInk : palette.subtle);

    return Semantics(
      button: true,
      enabled: enabled,
      label: agent.isEmpty
          ? strings.clarificationSubmit
          : strings.clarificationSubmitSemantics(agent),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: Key('clarification_submit_${widget.clarification.requestId}'),
          borderRadius: CompozyRadius.pill,
          onTap: enabled ? _submit : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 96),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: background,
                borderRadius: CompozyRadius.pill,
                border: Border.all(
                  color: enabled || isBusy ? background : palette.line,
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isBusy) ...[
                    SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: foreground,
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    isBusy
                        ? strings.clarificationSubmitting
                        : strings.clarificationSubmit,
                    style: TextStyle(
                      color: foreground,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
