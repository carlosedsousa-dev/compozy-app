import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../settings/settings_repository.dart';
import 'compozy_theme.dart';

/// Localized labels for the three theme mode options plus the compact
/// toggle's destination tooltips.
///
/// Defaults to the English option names so existing call sites keep rendering
/// the same segmented text. The compact tooltips have no built-in copy: they
/// come from the string table at the call site and fall back to the
/// destination mode's name.
class ThemeModeLabels {
  final String dark;
  final String light;
  final String system;

  /// Tooltip/semantics for the compact toggle when the destination is dark.
  final String? switchToDark;

  /// Tooltip/semantics for the compact toggle when the destination is light.
  final String? switchToLight;

  const ThemeModeLabels({
    this.dark = 'Dark',
    this.light = 'Light',
    this.system = 'System',
    this.switchToDark,
    this.switchToLight,
  });

  static const ThemeModeLabels english = ThemeModeLabels();
}

/// Interactive toggle allowing users to switch between Compozy Dark Mode,
/// Light Mode, or System preference.
///
/// Supports both a compact icon action (for top app bars and headers)
/// and a segmented selector (for settings screens).
class ThemeModeToggle extends ConsumerWidget {
  final bool isSegmented;
  final ValueChanged<ThemeMode>? onThemeChanged;
  final ThemeModeLabels labels;

  const ThemeModeToggle({
    super.key,
    this.isSegmented = false,
    this.onThemeChanged,
    this.labels = ThemeModeLabels.english,
  });

  const ThemeModeToggle.compact({
    super.key,
    this.onThemeChanged,
    this.labels = ThemeModeLabels.english,
  }) : isSegmented = false;

  const ThemeModeToggle.segmented({
    super.key,
    this.onThemeChanged,
    this.labels = ThemeModeLabels.english,
  }) : isSegmented = true;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final currentMode = settings.themeMode;
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isSegmented) {
      return _buildSegmentedSelector(context, ref, currentMode, palette);
    }

    return _buildCompactToggle(context, ref, currentMode, isDark, palette);
  }

  Widget _buildCompactToggle(
    BuildContext context,
    WidgetRef ref,
    ThemeMode currentMode,
    bool isDark,
    CompozyPalette palette,
  ) {
    final isCurrentlyLight = currentMode == ThemeMode.light ||
        (currentMode == ThemeMode.system && !isDark);
    // Localized destination copy comes from the string table at the call site;
    // the mode name is only a fallback for a toggle built without it.
    final destinationTooltip = isCurrentlyLight
        ? (labels.switchToDark ?? labels.dark)
        : (labels.switchToLight ?? labels.light);

    return Semantics(
      label: destinationTooltip,
      button: true,
      child: IconButton(
        key: const Key('theme_mode_toggle'),
        padding: const EdgeInsets.all(12),
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        tooltip: destinationTooltip,
        icon: Icon(
          isCurrentlyLight ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
          size: 18,
          color: palette.fg,
        ),
        onPressed: () {
          final nextMode = isCurrentlyLight ? ThemeMode.dark : ThemeMode.light;
          ref.read(settingsProvider.notifier).updateThemeMode(nextMode);
          onThemeChanged?.call(nextMode);
        },
      ),
    );
  }

  Widget _buildSegmentedSelector(
    BuildContext context,
    WidgetRef ref,
    ThemeMode currentMode,
    CompozyPalette palette,
  ) {
    final activeBg = palette.primary;
    final activeFg = palette.primaryInk;
    final inactiveBg = palette.surface2;
    final inactiveFg = palette.muted;
    final borderColor = palette.line;

    final options = [
      (ThemeMode.dark, labels.dark, Icons.dark_mode_outlined, const Key('theme_option_dark')),
      (ThemeMode.light, labels.light, Icons.light_mode_outlined, const Key('theme_option_light')),
      (ThemeMode.system, labels.system, Icons.brightness_auto_outlined, const Key('theme_option_system')),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: inactiveBg,
        borderRadius: CompozyRadius.input,
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        children: options.map((option) {
          final mode = option.$1;
          final label = option.$2;
          final icon = option.$3;
          final key = option.$4;
          final isSelected = currentMode == mode;

          return Expanded(
            child: Material(
              color: isSelected ? activeBg : Colors.transparent,
              borderRadius: CompozyRadius.input,
              child: InkWell(
                key: key,
                borderRadius: CompozyRadius.input,
                onTap: () {
                  ref.read(settingsProvider.notifier).updateThemeMode(mode);
                  onThemeChanged?.call(mode);
                },
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                    // Localized labels are longer than the English defaults, so
                    // scale the icon + label pair down instead of overflowing.
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              icon,
                              size: 15,
                              color: isSelected ? activeFg : inactiveFg,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              label,
                              maxLines: 1,
                              softWrap: false,
                              style: TextStyle(
                                color: isSelected ? activeFg : inactiveFg,
                                fontSize: 12,
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
