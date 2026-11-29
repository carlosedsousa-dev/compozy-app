import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/app_strings.dart';
import '../../../core/presentation/compozy_feedback.dart';
import '../../../core/theme/compozy_theme.dart';
import '../data/loop_repository_impl.dart';
import '../domain/repositories/loop_repository.dart';
import 'widgets/loop_status_pill.dart';

/// Modal bottom sheet for configuring and dispatching a CompozyOS Loop run.
/// Parses loop inputs dynamically, validates required and JSON parameters live,
/// and dispatches the run to the daemon in the active workspace.
class RunLoopSheet extends ConsumerStatefulWidget {
  final LoopDefinition loop;
  final LoopRepository? repository;
  final ValueChanged<LoopRunResult>? onRunCompleted;

  const RunLoopSheet({
    super.key,
    required this.loop,
    this.repository,
    this.onRunCompleted,
  });

  @override
  ConsumerState<RunLoopSheet> createState() => _RunLoopSheetState();
}

class _RunLoopSheetState extends ConsumerState<RunLoopSheet> {
  final _formKey = GlobalKey<FormState>();

  final Map<String, TextEditingController> _textControllers = {};
  final Map<String, bool> _boolValues = {};
  final Map<String, String> _initialTextValues = {};
  final Map<String, bool> _initialBoolValues = {};

  bool _isLoading = false;
  String? _errorMessage;
  LoopRunResult? _result;

  @override
  void initState() {
    super.initState();
    _initializeFormFields();
  }

  void _initializeFormFields() {
    widget.loop.inputs.forEach((key, rawSpec) {
      String type = 'string';
      dynamic defaultValue;

      if (rawSpec is Map) {
        type = rawSpec['type']?.toString().toLowerCase() ?? 'string';
        defaultValue = rawSpec['default'];
      } else if (rawSpec is String) {
        type = rawSpec.toLowerCase();
      }

      if (type == 'boolean' || type == 'bool') {
        final bVal = defaultValue is bool ? defaultValue : false;
        _boolValues[key] = bVal;
        _initialBoolValues[key] = bVal;
      } else {
        final strVal = defaultValue != null ? defaultValue.toString() : '';
        final controller = TextEditingController(text: strVal);
        controller.addListener(_onFieldChanged);
        _textControllers[key] = controller;
        _initialTextValues[key] = strVal;
      }
    });
  }

  void _onFieldChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    for (final controller in _textControllers.values) {
      controller.removeListener(_onFieldChanged);
      controller.dispose();
    }
    super.dispose();
  }

  bool get _isDirty {
    if (_result != null) return false;
    for (final entry in _textControllers.entries) {
      final initial = _initialTextValues[entry.key] ?? '';
      if (entry.value.text != initial) return true;
    }
    for (final entry in _boolValues.entries) {
      final initial = _initialBoolValues[entry.key] ?? false;
      if (entry.value != initial) return true;
    }
    return false;
  }

  LoopRepository get _effectiveRepository {
    return widget.repository ?? ref.read(loopRepositoryProvider);
  }

  String? _getValidationReason() {
    for (final entry in widget.loop.inputs.entries) {
      final key = entry.key;
      final spec = entry.value;

      String type = 'string';
      bool isRequired = false;
      dynamic defaultValue;

      if (spec is Map) {
        type = spec['type']?.toString().toLowerCase() ?? 'string';
        isRequired = spec['required'] == true;
        defaultValue = spec['default'];
      } else if (spec is String) {
        type = spec.toLowerCase();
      }

      if (key == 'slug' && !isRequired && defaultValue == null) {
        isRequired = true;
      }

      final isBool = type == 'boolean' || type == 'bool';
      if (isBool) continue;

      final val = _textControllers[key]?.text.trim() ?? '';
      if (isRequired && val.isEmpty) {
        return context.strings.loopsRequiredField(key);
      }

      final isNumber = type == 'integer' || type == 'number' || type == 'int';
      if (isNumber && val.isNotEmpty) {
        if (num.tryParse(val) == null) {
          return context.strings.loopsInvalidNumber(key);
        }
      }

      final isJson = type == 'json' || type == 'object' || type == 'array';
      if (isJson && val.isNotEmpty) {
        try {
          jsonDecode(val);
        } on FormatException catch (_) {
          return context.strings.loopsFixInvalidJson(key);
        }
      }
    }
    return null;
  }

  Future<bool> _confirmDiscardChanges() async {
    if (!_isDirty) return true;
    final palette = context.palette;

    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: palette.card,
        shape: const RoundedRectangleBorder(borderRadius: CompozyRadius.card),
        title: Text(
          context.strings.loopsDiscardChangesTitle,
          style: TextStyle(
            color: palette.fgStrong,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          context.strings.loopsDiscardChangesBody,
          style: TextStyle(
            color: palette.muted,
            fontSize: 13,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              context.strings.loopsKeepEditing,
              style: TextStyle(
                color: palette.fgStrong,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: palette.danger,
              foregroundColor: Colors.white,
              shape: const RoundedRectangleBorder(
                borderRadius: CompozyRadius.pill,
              ),
            ),
            child: Text(context.strings.loopsDiscard),
          ),
        ],
      ),
    );
    return discard ?? false;
  }

  Future<void> _submitRun() async {
    if (_isLoading) return;

    setState(() {
      _errorMessage = null;
    });

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final reason = _getValidationReason();
    if (reason != null) {
      return;
    }

    final inputs = <String, dynamic>{};
    widget.loop.inputs.forEach((key, rawSpec) {
      String type = 'string';
      if (rawSpec is Map) {
        type = rawSpec['type']?.toString().toLowerCase() ?? 'string';
      } else if (rawSpec is String) {
        type = rawSpec.toLowerCase();
      }

      if (type == 'boolean' || type == 'bool') {
        inputs[key] = _boolValues[key] ?? false;
      } else if (type == 'integer' || type == 'int') {
        final text = _textControllers[key]?.text.trim() ?? '';
        if (text.isNotEmpty) {
          inputs[key] = int.tryParse(text) ?? text;
        }
      } else if (type == 'number') {
        final text = _textControllers[key]?.text.trim() ?? '';
        if (text.isNotEmpty) {
          inputs[key] = num.tryParse(text) ?? text;
        }
      } else if (type == 'json' || type == 'object' || type == 'array') {
        final text = _textControllers[key]?.text.trim() ?? '';
        if (text.isNotEmpty) {
          try {
            inputs[key] = jsonDecode(text);
          } catch (_) {
            inputs[key] = text;
          }
        }
      } else {
        final text = _textControllers[key]?.text.trim() ?? '';
        if (text.isNotEmpty) {
          inputs[key] = text;
        }
      }
    });

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await _effectiveRepository.runLoop(
        widget.loop.name,
        inputs: inputs,
      );

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _result = result;
      });

      showCompozySnack(
        context,
        context.strings.loopsDispatchedSnack(result.runId),
      );
      compozyHaptic();

      widget.onRunCompleted?.call(result);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });

      showCompozySnack(
        context,
        context.strings.loopsDispatchFailed,
        isError: true,
      );
      compozyHaptic();
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final keyboardBottom = MediaQuery.viewInsetsOf(context).bottom;

    return PopScope(
      canPop: !_isDirty || _result != null,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldPop = await _confirmDiscardChanges();
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Container(
        key: const Key('run_loop_bottom_sheet'),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          border: Border(
            top: BorderSide(color: palette.line, width: 1),
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.only(bottom: keyboardBottom),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top drag handle
                  Center(
                    child: Container(
                      margin: const EdgeInsets.only(top: 12, bottom: 8),
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: palette.lineStrong,
                        borderRadius: CompozyRadius.pill,
                      ),
                    ),
                  ),

                  // Header: Loop title, Category badge, Close button
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 12, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      context.strings
                                          .loopsRunTitle(widget.loop.name),
                                      style: TextStyle(
                                        color: palette.fgStrong,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _CategoryPill(category: widget.loop.categoryDisplay),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                context.strings.loopsRunSubtitle,
                                style: TextStyle(
                                  color: palette.muted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          key: const Key('close_run_loop_sheet_button'),
                          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                          tooltip: context.strings.loopsClose,
                          icon: Icon(
                            Icons.close,
                            color: palette.muted,
                            size: 20,
                          ),
                          onPressed: () async {
                            final canClose = await _confirmDiscardChanges();
                            if (canClose && context.mounted) {
                              Navigator.of(context).pop();
                            }
                          },
                        ),
                      ],
                    ),
                  ),

                  Divider(color: palette.line, height: 1),

                  // Main Body: Result View OR Form View
                  if (_result != null)
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                        child: _buildResultView(context),
                      ),
                    )
                  else ...[
                    Flexible(
                      child: SingleChildScrollView(
                        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                        child: _buildFormView(context),
                      ),
                    ),
                    Divider(color: palette.line, height: 1),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                      child: _buildSubmitSection(context),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubmitSection(BuildContext context) {
    final palette = context.palette;
    final validationReason = _getValidationReason();
    final isValid = validationReason == null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (validationReason != null) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: 14,
                  color: palette.warning,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    validationReason,
                    key: const Key('run_loop_disabled_reason'),
                    style: TextStyle(
                      color: palette.warning,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            key: const Key('run_loop_submit_button'),
            onPressed: (_isLoading || !isValid) ? null : _submitRun,
            style: ElevatedButton.styleFrom(
              backgroundColor: palette.primary,
              foregroundColor: palette.primaryInk,
              disabledBackgroundColor: palette.surface2,
              disabledForegroundColor: palette.subtle,
              elevation: 0,
              shape: const RoundedRectangleBorder(
                borderRadius: CompozyRadius.pill,
              ),
            ),
            child: _isLoading
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: palette.primaryInk,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.play_arrow_rounded,
                        size: 18,
                        color: isValid ? palette.primaryInk : palette.subtle,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        context.strings.loopsRunLoop,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isValid ? palette.primaryInk : palette.subtle,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultView(BuildContext context) {
    final palette = context.palette;
    final result = _result!;
    final outcome = result.outcome;
    final outcomeColor = loopOutcomeColor(context, outcome);
    final isDegraded = outcome == LoopRunOutcome.exhausted ||
        outcome == LoopRunOutcome.stalled ||
        outcome == LoopRunOutcome.failed ||
        outcome == LoopRunOutcome.blocked ||
        outcome == LoopRunOutcome.cancelled;

    return Column(
      key: const Key('run_loop_success_banner'),
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 12),
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: outcomeColor.withValues(alpha: 0.12),
            shape: BoxShape.circle,
            border: Border.all(
              color: outcomeColor.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Icon(
            loopOutcomeIcon(outcome),
            color: outcomeColor,
            size: 32,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          _resultTitle(outcome),
          key: const Key('run_loop_result_title'),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: palette.fgStrong,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _resultSubtitle(result),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isDegraded ? outcomeColor : palette.muted,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 20),

        // Result Details Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: palette.surface2,
            borderRadius: CompozyRadius.card,
            border: Border.all(color: palette.line, width: 1),
          ),
          child: Column(
            children: [
              _buildResultRow(
                context: context,
                label: context.strings.loopsRunId,
                value: result.runId,
                valueKey: const Key('run_loop_result_id'),
                monospace: true,
              ),
              Divider(color: palette.line, height: 24),
              _buildResultRow(
                context: context,
                label: context.strings.loopsStatusLabel,
                value: loopRunStatusLabel(context, result),
                valueKey: const Key('run_loop_result_status'),
                badgeColor: outcomeColor,
              ),
              if (result.iterationCap != null) ...[
                Divider(color: palette.line, height: 24),
                _buildResultRow(
                  context: context,
                  label: context.strings.loopsIterationCap,
                  value: '${result.iterationCap}',
                  valueKey: const Key('run_loop_result_iteration_cap'),
                  monospace: true,
                ),
              ],
              if (result.onExhausted != null) ...[
                Divider(color: palette.line, height: 24),
                _buildResultRow(
                  context: context,
                  label: context.strings.loopsOnExhausted,
                  value: result.onExhausted!,
                  valueKey: const Key('run_loop_result_on_exhausted'),
                ),
              ],
              if (result.loopName != null) ...[
                Divider(color: palette.line, height: 24),
                _buildResultRow(
                  context: context,
                  label: context.strings.loopsLoopName,
                  value: result.loopName!,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Done Action Button (Inverted Monochrome Pill)
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            key: const Key('run_loop_done_button'),
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: palette.primary,
              foregroundColor: palette.primaryInk,
              elevation: 0,
              shape: const RoundedRectangleBorder(
                borderRadius: CompozyRadius.pill,
              ),
            ),
            child: Text(
              context.strings.loopsDone,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _resultTitle(LoopRunOutcome outcome) {
    final strings = context.strings;
    switch (outcome) {
      case LoopRunOutcome.exhausted:
        return strings.loopsResultExhaustedTitle;
      case LoopRunOutcome.stalled:
        return strings.loopsResultStalledTitle;
      case LoopRunOutcome.failed:
        return strings.loopsResultFailedTitle;
      case LoopRunOutcome.blocked:
        return strings.loopsResultBlockedTitle;
      case LoopRunOutcome.cancelled:
        return strings.loopsResultCancelledTitle;
      case LoopRunOutcome.queued:
      case LoopRunOutcome.running:
      case LoopRunOutcome.done:
      case LoopRunOutcome.noOp:
      case LoopRunOutcome.unknown:
        return strings.loopsResultDispatchedTitle;
    }
  }

  String _resultSubtitle(LoopRunResult result) {
    final strings = context.strings;
    switch (result.outcome) {
      case LoopRunOutcome.exhausted:
        return strings.loopsResultExhaustedBody;
      case LoopRunOutcome.stalled:
        return strings.loopsResultStalledBody;
      case LoopRunOutcome.failed:
      case LoopRunOutcome.blocked:
      case LoopRunOutcome.cancelled:
      case LoopRunOutcome.noOp:
      case LoopRunOutcome.unknown:
        return strings.loopsResultDaemonStatus(
          loopRunStatusLabel(context, result),
        );
      case LoopRunOutcome.queued:
      case LoopRunOutcome.running:
      case LoopRunOutcome.done:
        return strings.loopsResultAcceptedBody;
    }
  }

  Widget _buildResultRow({
    required BuildContext context,
    required String label,
    required String value,
    Key? valueKey,
    bool monospace = false,
    Color? badgeColor,
  }) {
    final palette = context.palette;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: palette.muted,
            fontSize: 13,
          ),
        ),
        if (badgeColor != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.15),
              borderRadius: CompozyRadius.pill,
              border: Border.all(
                color: badgeColor.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Text(
              value,
              key: valueKey,
              style: TextStyle(
                color: badgeColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                fontFamily: monospace ? 'monospace' : null,
              ),
            ),
          )
        else
          Text(
            value,
            key: valueKey,
            style: TextStyle(
              color: palette.fgStrong,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              fontFamily: monospace ? 'monospace' : null,
            ),
          ),
      ],
    );
  }

  Widget _buildFormView(BuildContext context) {
    final palette = context.palette;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Error Banner if present
          if (_errorMessage != null) ...[
            Container(
              key: const Key('run_loop_error'),
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: palette.danger.withValues(alpha: 0.1),
                borderRadius: CompozyRadius.input,
                border: Border.all(color: palette.danger, width: 1),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline,
                    color: palette.danger,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: TextStyle(
                        color: palette.danger,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Description
          Text(
            widget.loop.description,
            style: TextStyle(
              color: palette.fg,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),

          // Goal if available
          if (widget.loop.goal.isNotEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: palette.surface2,
                borderRadius: CompozyRadius.input,
                border: Border.all(color: palette.line, width: 1),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.flag_outlined,
                    size: 14,
                    color: palette.info,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.loop.goal,
                      style: TextStyle(
                        color: palette.muted,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Section Title
          Text(
            context.strings.loopsParametersLabel,
            style: TextStyle(
              color: palette.muted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),

          // Inputs Form Fields
          if (widget.loop.inputs.isEmpty)
            Container(
              key: const Key('run_loop_no_inputs'),
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.surface2,
                borderRadius: CompozyRadius.input,
                border: Border.all(color: palette.line, width: 1),
              ),
              child: Text(
                context.strings.loopsNoInputsForLoop,
                style: TextStyle(
                  color: palette.muted,
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                ),
              ),
            )
          else
            ...widget.loop.inputs.entries.map((e) => _buildFieldForEntry(context, e)),
        ],
      ),
    );
  }

  Widget _buildFieldForEntry(BuildContext context, MapEntry<String, dynamic> entry) {
    final palette = context.palette;
    final key = entry.key;
    final spec = entry.value;

    String type = 'string';
    String description = '';
    bool isRequired = false;
    dynamic defaultValue;

    if (spec is Map) {
      type = spec['type']?.toString().toLowerCase() ?? 'string';
      description = spec['description']?.toString() ?? '';
      isRequired = spec['required'] == true;
      defaultValue = spec['default'];
    } else if (spec is String) {
      type = spec.toLowerCase();
    }

    // Default required rule: slug is required if not specified
    if (key == 'slug' && !isRequired && defaultValue == null) {
      isRequired = true;
    }

    final isBool = type == 'boolean' || type == 'bool';
    final isNumber = type == 'integer' || type == 'number' || type == 'int';
    final isJson = type == 'json' || type == 'object' || type == 'array';

    if (isBool) {
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: palette.surface2,
          borderRadius: CompozyRadius.input,
          border: Border.all(color: palette.line, width: 1),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        key,
                        style: TextStyle(
                          fontFamily: 'monospace',
                          color: palette.fgStrong,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const _TypePill(type: 'boolean'),
                    ],
                  ),
                  if (description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        color: palette.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Switch(
              key: Key('run_loop_input_$key'),
              value: _boolValues[key] ?? false,
              activeThumbColor: palette.fgStrong,
              activeTrackColor: palette.lineStrong,
              inactiveThumbColor: palette.muted,
              inactiveTrackColor: palette.desk,
              onChanged: (val) {
                setState(() {
                  _boolValues[key] = val;
                });
              },
            ),
          ],
        ),
      );
    }

    // Number, JSON, or text field
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.surface2,
        borderRadius: CompozyRadius.input,
        border: Border.all(color: palette.line, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                key,
                style: TextStyle(
                  fontFamily: 'monospace',
                  color: palette.fgStrong,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              _TypePill(type: type),
              if (isRequired) ...[
                const SizedBox(width: 6),
                Text(
                  context.strings.loopsFieldRequiredMark,
                  style: TextStyle(
                    color: palette.warning,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
          if (description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              description,
              style: TextStyle(
                color: palette.muted,
                fontSize: 12,
              ),
            ),
          ],
          const SizedBox(height: 8),
          TextFormField(
            key: Key('run_loop_input_$key'),
            controller: _textControllers[key],
            autovalidateMode: AutovalidateMode.onUserInteraction,
            keyboardType: isNumber
                ? TextInputType.number
                : (isJson ? TextInputType.multiline : TextInputType.text),
            maxLines: isJson ? 3 : 1,
            style: TextStyle(
              color: palette.fgStrong,
              fontSize: 13,
              fontFamily: 'monospace',
            ),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: palette.card,
              hintText: defaultValue != null
                  ? context.strings.loopsDefaultValue('$defaultValue')
                  : context.strings.loopsEnterField(key),
              hintStyle: TextStyle(
                color: palette.subtle,
                fontSize: 13,
                fontFamily: 'monospace',
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: CompozyRadius.input,
                borderSide: BorderSide(color: palette.line, width: 1),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: CompozyRadius.input,
                borderSide: BorderSide(color: palette.line, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: CompozyRadius.input,
                borderSide: BorderSide(color: palette.fgStrong, width: 1),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: CompozyRadius.input,
                borderSide: BorderSide(color: palette.danger, width: 1),
              ),
              errorStyle: TextStyle(
                color: palette.danger,
                fontSize: 12,
              ),
            ),
            validator: (value) {
              final val = value?.trim() ?? '';
              if (isRequired && val.isEmpty) {
                return context.strings.loopsRequiredField(key);
              }
              if (isNumber && val.isNotEmpty) {
                if (num.tryParse(val) == null) {
                  return context.strings.loopsInvalidNumber(key);
                }
              }
              if (isJson && val.isNotEmpty) {
                try {
                  jsonDecode(val);
                } on FormatException catch (e) {
                  final friendly = e.message.contains('Unexpected end of input')
                      ? context.strings.loopsMissingClosingBracket
                      : e.message;
                  return context.strings.loopsInvalidJsonField(key, friendly);
                }
              }
              return null;
            },
          ),
        ],
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  final String category;

  const _CategoryPill({required this.category});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: palette.surface2,
        borderRadius: CompozyRadius.pill,
        border: Border.all(color: palette.line, width: 1),
      ),
      child: Text(
        category,
        style: TextStyle(
          color: palette.info,
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _TypePill extends StatelessWidget {
  final String type;

  const _TypePill({required this.type});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: palette.canvas,
        borderRadius: CompozyRadius.pill,
        border: Border.all(color: palette.lineSoft, width: 1),
      ),
      child: Text(
        type,
        style: TextStyle(
          fontFamily: 'monospace',
          color: palette.info,
          fontSize: 11,
        ),
      ),
    );
  }
}
