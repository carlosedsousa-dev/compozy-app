import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/app_strings.dart';
import '../../../core/presentation/settings_route.dart';
import '../../../core/presentation/workspace_catalog.dart';
import '../../../core/settings/settings_repository.dart';
import '../../../core/theme/compozy_theme.dart';
import '../../../core/presentation/compozy_feedback.dart';
import 'connection_banner.dart';

/// Opens the single connection surface: a bottom sheet on narrow viewports and
/// a dialog from 600dp up. Both variants expose the same information and the
/// same three actions (Retry, Open Settings, Disconnect).
Future<void> showConnectionStatusModal(BuildContext context) {
  compozyHaptic();
  final isWide = MediaQuery.sizeOf(context).width >= 600;

  if (isWide) {
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) => const _ConnectionStatusDialog(),
    );
  }

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _ConnectionStatusSheet(),
  );
}

class _ConnectionStatusDialog extends StatelessWidget {
  const _ConnectionStatusDialog();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: palette.canvas,
            borderRadius: CompozyRadius.card,
            border: Border.all(color: palette.line, width: 1),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: SingleChildScrollView(
              child: _ConnectionStatusPanel(
                key: const Key('connection_modal'),
                showDragHandle: false,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ConnectionStatusSheet extends StatelessWidget {
  const _ConnectionStatusSheet();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      decoration: BoxDecoration(
        color: palette.canvas,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        border: Border(top: BorderSide(color: palette.line, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.9,
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: _ConnectionStatusPanel(
                key: const Key('connection_modal'),
                showDragHandle: true,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ConnectionStatusPanel extends ConsumerWidget {
  final bool showDragHandle;

  const _ConnectionStatusPanel({
    super.key,
    required this.showDragHandle,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final settings = ref.watch(settingsProvider);
    final reportAsync = ref.watch(connectionReportProvider);
    final workspaceAsync = ref.watch(activeWorkspaceProvider);

    final isChecking = reportAsync.isLoading;
    final report = reportAsync.value;
    final isOnline = report?.isOnline ?? false;
    final error = report?.error;

    final strings = context.strings;
    final workspace = workspaceAsync.value;
    final workspaceLabel = workspace?.workspace?.displayName ??
        (workspace?.needsSelection == true
            ? strings.selectWorkspace
            : strings.connectionNoWorkspace);
    final workspaceDetail = _workspaceDetail(strings, workspace);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showDragHandle) ...[
          Center(
            child: Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: palette.lineStrong,
                borderRadius: CompozyRadius.pill,
              ),
            ),
          ),
        ],
        Row(
          children: [
            Expanded(
              child: Text(
                strings.connectionModalTitle,
                style: TextStyle(
                  color: palette.fgStrong,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.2,
                ),
              ),
            ),
            _StatusBadge(
              isChecking: isChecking,
              isOnline: isOnline,
            ),
            const SizedBox(width: 4),
            IconButton(
              key: const Key('connection_modal_close'),
              tooltip: strings.connectionClose,
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              padding: EdgeInsets.zero,
              icon: Icon(Icons.close, size: 18, color: palette.muted),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: CompozyRadius.card,
            border: Border.all(color: palette.line, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _InfoRow(
                label: strings.connectionStatusLabel,
                value: isChecking
                    ? strings.connectionCheckingShort
                    : (isOnline
                        ? strings.connectionStatusOnline
                        : strings.connectionStatusOffline),
                valueColor: isChecking
                    ? palette.muted
                    : (isOnline ? palette.success : palette.danger),
                valueKey: const Key('connection_modal_status_value'),
              ),
              _divider(palette),
              _InfoRow(
                label: strings.connectionBaseUrlLabel,
                value: settings.baseUrl,
                monospace: true,
                valueKey: const Key('connection_modal_base_url'),
              ),
              _divider(palette),
              _InfoRow(
                label: strings.connectionWorkspaceLabel,
                value: workspaceLabel,
                detail: workspaceDetail,
                valueKey: const Key('connection_modal_workspace'),
              ),
            ],
          ),
        ),
        if (!isChecking && !isOnline) ...[
          const SizedBox(height: 16),
          Container(
            key: const Key('connection_modal_error'),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: palette.card,
              borderRadius: CompozyRadius.input,
              border: Border.all(color: palette.danger, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.connectionLastError,
                  style: TextStyle(
                    color: palette.danger,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  error ?? strings.connectionDefaultError,
                  style: TextStyle(
                    color: palette.fg,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),
        ElevatedButton(
          key: const Key('connection_modal_retry'),
          onPressed: isChecking
              ? null
              : () {
                  compozyHaptic();
                  ref.invalidate(connectionReportProvider);
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: palette.primary,
            foregroundColor: palette.primaryInk,
            disabledBackgroundColor: palette.elevated,
            disabledForegroundColor: palette.muted,
            elevation: 0,
            minimumSize: const Size(double.infinity, 48),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            shape: const RoundedRectangleBorder(
              borderRadius: CompozyRadius.pill,
            ),
          ),
          child: Text(
            isChecking ? strings.connectionCheckingShort : strings.connectionRetry,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          key: const Key('connection_modal_settings'),
          onPressed: () {
            final navigator = Navigator.of(context);
            compozyHaptic();
            navigator.pop();
            navigator.push(compozySettingsRoute());
          },
          style: OutlinedButton.styleFrom(
            foregroundColor: palette.fgStrong,
            side: BorderSide(color: palette.lineStrong, width: 1),
            minimumSize: const Size(double.infinity, 48),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            shape: const RoundedRectangleBorder(
              borderRadius: CompozyRadius.pill,
            ),
          ),
          child: Text(
            strings.connectionOpenSettings,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 4),
        TextButton(
          key: const Key('connection_modal_disconnect'),
          onPressed: () => _confirmDisconnect(context, ref),
          style: TextButton.styleFrom(
            foregroundColor: palette.danger,
            minimumSize: const Size(double.infinity, 48),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            shape: const RoundedRectangleBorder(
              borderRadius: CompozyRadius.pill,
            ),
          ),
          child: Text(
            strings.connectionDisconnect,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: palette.danger,
            ),
          ),
        ),
      ],
    );
  }

  static String? _workspaceDetail(
    AppStrings strings,
    ActiveWorkspace? workspace,
  ) {
    if (workspace == null) return null;
    final resolved = workspace.workspace;
    if (resolved != null) {
      return resolved.displayName == resolved.id ? null : resolved.id;
    }
    if (workspace.needsSelection) {
      return strings.connectionWorkspaceMulti;
    }
    return strings.connectionWorkspaceNone;
  }

  Future<void> _confirmDisconnect(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) => const _DisconnectConfirmationDialog(),
    );
    if (confirmed != true) return;

    await ref.read(settingsProvider.notifier).setConfirmedConnection(false);
    ref.invalidate(connectionReportProvider);
    if (context.mounted) {
      Navigator.of(context).pop();
    }
  }

  static Widget _divider(CompozyPalette palette) {
    return Divider(height: 1, thickness: 1, color: palette.lineSoft);
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isChecking;
  final bool isOnline;

  const _StatusBadge({
    required this.isChecking,
    required this.isOnline,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final strings = context.strings;
    final color = isChecking
        ? palette.muted
        : (isOnline ? palette.success : palette.danger);
    final label = isChecking
        ? strings.connectionCheckingShort
        : (isOnline
            ? strings.connectionStatusOnline
            : strings.connectionStatusOffline);

    return Container(
      key: const Key('connection_modal_status'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: CompozyRadius.pill,
        border: Border.all(color: palette.line, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final String? detail;
  final bool monospace;
  final Color? valueColor;
  final Key? valueKey;

  const _InfoRow({
    required this.label,
    required this.value,
    this.detail,
    this.monospace = false,
    this.valueColor,
    this.valueKey,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: palette.muted,
              fontSize: 11,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            key: valueKey,
            style: TextStyle(
              color: valueColor ?? palette.fgStrong,
              fontSize: 13,
              fontWeight: FontWeight.w500,
              height: 1.35,
              fontFamily: monospace ? 'monospace' : null,
            ),
          ),
          if (detail != null) ...[
            const SizedBox(height: 2),
            Text(
              detail!,
              style: TextStyle(
                color: palette.muted,
                fontSize: 11,
                height: 1.4,
                fontFamily: monospace ? 'monospace' : null,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DisconnectConfirmationDialog extends StatelessWidget {
  const _DisconnectConfirmationDialog();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final strings = context.strings;

    return AlertDialog(
      key: const Key('connection_disconnect_confirmation'),
      backgroundColor: palette.canvas,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: CompozyRadius.card,
        side: BorderSide(color: palette.line, width: 1),
      ),
      title: Text(
        strings.connectionDisconnectTitle,
        style: TextStyle(
          color: palette.fgStrong,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      content: Text(
        strings.connectionDisconnectBody,
        style: TextStyle(color: palette.muted, fontSize: 13, height: 1.45),
      ),
      actions: [
        TextButton(
          key: const Key('connection_disconnect_cancel'),
          onPressed: () => Navigator.of(context).pop(false),
          style: TextButton.styleFrom(foregroundColor: palette.muted),
          child: Text(strings.connectionCancel),
        ),
        TextButton(
          key: const Key('connection_disconnect_confirm'),
          onPressed: () {
            compozyHaptic();
            Navigator.of(context).pop(true);
          },
          style: TextButton.styleFrom(foregroundColor: palette.danger),
          child: Text(strings.connectionDisconnect),
        ),
      ],
    );
  }
}
