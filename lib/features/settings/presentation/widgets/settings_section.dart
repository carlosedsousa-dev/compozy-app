import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/compozy_theme.dart';

/// Bordered card that groups one topic inside a settings subpage.
class SettingsSectionCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const SettingsSectionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: CompozyRadius.card,
        border: Border.all(color: palette.line, width: 1),
      ),
      child: child,
    );
  }
}

/// Section title with its leading icon, announced as a header.
class SettingsSectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;

  const SettingsSectionHeader({
    super.key,
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Row(
      children: [
        Icon(icon, size: 16, color: palette.fgStrong),
        const SizedBox(width: 8),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: palette.fgStrong,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Small label shown above an input.
class SettingsFieldLabel extends StatelessWidget {
  final String label;

  const SettingsFieldLabel({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Text(
      label,
      style: TextStyle(
        color: palette.muted,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

/// Low-emphasis helper copy shown under a field.
class SettingsHelpText extends StatelessWidget {
  final String text;

  const SettingsHelpText({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Text(
      text,
      style: TextStyle(color: palette.subtle, fontSize: 11, height: 1.4),
    );
  }
}

/// Input decoration shared by the daemon fields, keeping the surface tokens
/// identical to the rest of the card.
InputDecoration settingsInputDecoration(
  BuildContext context, {
  required String hint,
  Widget? suffixIcon,
}) {
  final palette = context.palette;

  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: palette.subtle, fontSize: 13),
    filled: true,
    fillColor: palette.surface2,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    suffixIcon: suffixIcon,
    border: OutlineInputBorder(
      borderRadius: CompozyRadius.input,
      borderSide: BorderSide(color: palette.line),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: CompozyRadius.input,
      borderSide: BorderSide(color: palette.line),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: CompozyRadius.input,
      borderSide: BorderSide(color: palette.fg, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: CompozyRadius.input,
      borderSide: BorderSide(color: palette.danger),
    ),
    errorStyle: TextStyle(color: palette.danger, fontSize: 12),
  );
}
