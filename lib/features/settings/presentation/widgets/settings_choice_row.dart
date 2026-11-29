import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/compozy_theme.dart';

/// Selectable row used by the language and workspace pickers.
///
/// One visual contract: label, optional detail, and a check when active.
class SettingsChoiceRow extends StatelessWidget {
  final String label;
  final String? detail;
  final bool isSelected;
  final VoidCallback onTap;

  const SettingsChoiceRow({
    super.key,
    required this.label,
    this.detail,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: Material(
        color: isSelected ? palette.surface2 : Colors.transparent,
        borderRadius: CompozyRadius.input,
        child: InkWell(
          onTap: onTap,
          borderRadius: CompozyRadius.input,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: CompozyRadius.input,
              border: Border.all(
                color: isSelected ? palette.lineStrong : palette.line,
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          color: palette.fgStrong,
                          fontSize: 13,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                      if (detail != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          detail!,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: palette.muted,
                            fontSize: 11,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (isSelected)
                  Icon(Icons.check, size: 18, color: palette.fgStrong),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
