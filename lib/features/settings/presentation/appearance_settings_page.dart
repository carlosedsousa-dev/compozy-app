import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings.dart';
import '../../../../core/theme/compozy_theme.dart';
import '../../../../core/theme/theme_mode_toggle.dart';
import 'widgets/settings_page_scaffold.dart';
import 'widgets/settings_section.dart';

/// Theme mode selection, unchanged in behaviour but hosted in its own page.
class AppearanceSettingsPage extends StatelessWidget {
  const AppearanceSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final strings = context.strings;

    return SettingsPageScaffold(
      title: strings.appearanceLabel,
      subtitle: strings.settingsAppearanceSubtitle,
      children: [
        SettingsSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SettingsSectionHeader(
                icon: Icons.palette_outlined,
                title: strings.settingsThemeSection,
              ),
              const SizedBox(height: 6),
              Text(
                strings.settingsThemeHelp,
                style: TextStyle(
                  color: palette.muted,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              ThemeModeToggle.segmented(
                key: const Key('settings_theme_mode_toggle'),
                labels: ThemeModeLabels(
                  dark: strings.themeDark,
                  light: strings.themeLight,
                  system: strings.themeSystem,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
