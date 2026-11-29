import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings.dart';
import '../../../../core/presentation/compozy_feedback.dart';
import '../../../../core/theme/compozy_theme.dart';

/// Chrome shared by every Settings subpage: a back affordance, the category
/// title, and the same centered reading column used by the Settings index.
class SettingsPageScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Widget> children;

  const SettingsPageScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final strings = context.strings;

    return Scaffold(
      backgroundColor: palette.desk,
      appBar: AppBar(
        backgroundColor: palette.canvas,
        elevation: 0,
        leading: IconButton(
          key: const Key('settings_subpage_back_button'),
          icon: Icon(Icons.arrow_back, color: palette.fg),
          tooltip: strings.settingsBack,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          onPressed: () {
            compozyHaptic();
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          title,
          style: TextStyle(
            color: palette.fgStrong,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: palette.line, height: 1),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 600;

          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isWide ? 680 : double.infinity,
              ),
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? 24 : 16,
                  vertical: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: palette.muted,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    for (final child in children) ...[
                      child,
                      const SizedBox(height: 16),
                    ],
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
