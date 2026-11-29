import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings.dart';
import '../../../../core/presentation/compozy_feedback.dart';
import '../../../../core/theme/compozy_theme.dart';
import '../../onboarding/presentation/onboarding_screen.dart';
import 'widgets/settings_page_scaffold.dart';
import 'widgets/settings_section.dart';

/// Entry point that replays the first-run introduction.
class OnboardingSettingsPage extends StatelessWidget {
  const OnboardingSettingsPage({super.key});

  Future<void> _replayOnboarding(BuildContext context) async {
    compozyHaptic();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => OnboardingScreen(
          replay: true,
          onFinished: () => Navigator.of(routeContext).pop(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final strings = context.strings;

    return SettingsPageScaffold(
      title: strings.settingsOnboardingTitle,
      subtitle: strings.settingsOnboardingDescription,
      children: [
        SettingsSectionCard(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Semantics(
            button: true,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                key: const Key('settings_replay_onboarding_button'),
                borderRadius: CompozyRadius.input,
                onTap: () => _replayOnboarding(context),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      children: [
                        Icon(Icons.replay, size: 18, color: palette.fg),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            strings.settingsReplayOnboarding,
                            style: TextStyle(
                              color: palette.fgStrong,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          size: 20,
                          color: palette.muted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
