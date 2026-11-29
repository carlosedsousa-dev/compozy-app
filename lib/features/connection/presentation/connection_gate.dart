import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/presentation/app_shell.dart';
import '../../../core/settings/settings_repository.dart';
import 'daemon_setup_screen.dart';

/// Gate widget placed at application root (`MaterialApp.home`).
///
/// Decides whether to route the user directly to [AppNavigationShell] or
/// require first-run daemon connectivity setup via [DaemonSetupScreen].
///
/// State matrix:
/// 1. `settings.hasConfirmedConnection == true` -> [AppNavigationShell] immediately,
///    even if the daemon is offline (the existing offline banner handles that).
/// 2. `settings.hasConfirmedConnection == false` -> [DaemonSetupScreen] on every platform.
///    First run always configures; there is no offline escape, so a user who
///    has not confirmed a connection never reaches the shell.
class ConnectionGate extends ConsumerWidget {
  final Widget? shellOverride;
  final Widget? setupOverride;
  final Future<Map<String, dynamic>?> Function(String url)? testConnectionOverride;

  const ConnectionGate({
    super.key,
    this.shellOverride,
    this.setupOverride,
    this.testConnectionOverride,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    if (settings.hasConfirmedConnection) {
      return shellOverride ?? const AppNavigationShell();
    }

    return setupOverride ??
        DaemonSetupScreen(
          testConnectionOverride: testConnectionOverride,
        );
  }
}
