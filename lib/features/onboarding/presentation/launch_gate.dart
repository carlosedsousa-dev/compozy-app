import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/settings/settings_repository.dart';
import '../../connection/presentation/connection_gate.dart';
import 'onboarding_screen.dart';

/// Root of the app: shows the first-run onboarding once, then hands over to
/// the connection gate. The flag lives in settings, so a reinstall or a cleared
/// data store shows the introduction again.
class AppLaunchGate extends ConsumerWidget {
  const AppLaunchGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    if (!settings.hasSeenOnboarding) {
      return OnboardingScreen(
        onFinished: () {
          ref.read(settingsProvider.notifier).setOnboardingSeen(true);
        },
      );
    }

    return const ConnectionGate();
  }
}
