import 'package:material_ui/material_ui.dart';

import '../../features/settings/presentation/settings_screen.dart';
import '../i18n/app_strings.dart';
import '../theme/compozy_theme.dart';
import 'compozy_feedback.dart';

/// Route presenting the daemon settings screen with a shell-independent header.
Route<void> compozySettingsRoute() {
  return MaterialPageRoute<void>(
    builder: (_) => const CompozySettingsRoute(),
  );
}

/// Pushes [CompozySettingsRoute] from [context].
Future<void> openCompozySettings(BuildContext context) {
  compozyHaptic();
  return Navigator.of(context).push(compozySettingsRoute());
}

/// Settings screen framed as a pushed route (back button + title).
class CompozySettingsRoute extends StatelessWidget {
  const CompozySettingsRoute({super.key});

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
          key: const Key('settings_back_button'),
          icon: Icon(Icons.arrow_back, color: palette.fg),
          tooltip: strings.settingsBack,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          onPressed: () {
            compozyHaptic();
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          strings.settingsLabel,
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
      body: const SettingsScreen(),
    );
  }
}
