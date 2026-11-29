import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/health_checker.dart';
import '../../../../core/theme/compozy_theme.dart';
import '../../../../core/i18n/app_strings.dart';

/// Latest daemon reachability result, including the failure detail.
class ConnectionReport {
  final bool isOnline;
  final String? error;

  const ConnectionReport.online()
      : isOnline = true,
        error = null;

  const ConnectionReport.offline(this.error) : isOnline = false;

  @override
  String toString() =>
      'ConnectionReport(isOnline: $isOnline, error: $error)';
}

/// Single source of truth for daemon connectivity.
///
/// The health checker retains the failure detail, so the connection surfaces
/// can explain an outage instead of only showing a red dot.
final connectionReportProvider = FutureProvider<ConnectionReport>((ref) async {
  final healthChecker = ref.watch(healthCheckerProvider);
  final isOnline = await healthChecker.checkHealth();
  if (isOnline) return const ConnectionReport.online();
  return ConnectionReport.offline(healthChecker.lastError);
});

/// Boolean view of [connectionReportProvider], kept for existing consumers.
final connectionStatusProvider = FutureProvider<bool>((ref) async {
  final report = await ref.watch(connectionReportProvider.future);
  return report.isOnline;
});

/// The only connection status affordance: a compact pill for the shell header.
///
/// Unknown state renders as a neutral "Checking…" — it is never reported as
/// offline. Tapping opens the connection details modal via [onTap].
class ConnectionStatusPill extends ConsumerWidget {
  final VoidCallback? onTap;

  const ConnectionStatusPill({
    super.key,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final asyncReport = ref.watch(connectionReportProvider);
    final strings = context.strings;

    final bool isChecking = asyncReport.isLoading;
    final bool isOnline = asyncReport.value?.isOnline ?? false;
    final statusColor = isChecking
        ? palette.muted
        : (isOnline ? palette.success : palette.danger);
    final label = isChecking
        ? strings.connectionChecking
        : (isOnline ? strings.connectionOnline : strings.connectionOffline);
    final key = isChecking
        ? 'connection_pill_checking'
        : (isOnline ? 'connection_pill_online' : 'connection_pill_offline');

    final pill = Container(
      key: Key(key),
      constraints: const BoxConstraints(minHeight: 36),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: statusColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );

    final semanticsLabel = isChecking
        ? strings.connectionCheckingSemantics
        : (isOnline
            ? strings.connectionOnlineSemantics
            : strings.connectionOfflineSemantics);

    return Semantics(
      label: semanticsLabel,
      button: onTap != null,
      child: Tooltip(
        message: strings.connectionDetailsTooltip,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: CompozyRadius.pill,
            onTap: onTap,
            child: pill,
          ),
        ),
      ),
    );
  }
}
