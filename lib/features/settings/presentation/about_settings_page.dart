import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_info.dart';
import '../../../../core/i18n/app_strings.dart';
import '../../../../core/presentation/compozy_feedback.dart';
import '../../../../core/theme/compozy_theme.dart';
import 'widgets/settings_page_scaffold.dart';
import 'widgets/settings_section.dart';

/// Version, license, repository and — only when the connection status knows
/// it — the daemon version.
class AboutSettingsPage extends StatelessWidget {
  /// Reported daemon version. `null` hides the row instead of guessing.
  final String? daemonVersion;

  const AboutSettingsPage({super.key, this.daemonVersion});

  static const String repositoryUrl =
      'https://github.com/carlosedsousa-dev/compozy-app';

  Future<void> _copyRepositoryLink(BuildContext context) async {
    compozyHaptic();
    await Clipboard.setData(const ClipboardData(text: repositoryUrl));
    if (context.mounted) {
      showCompozySnack(context, context.strings.settingsAboutLinkCopied);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final strings = context.strings;
    final reportedVersion = daemonVersion?.trim();

    return SettingsPageScaffold(
      title: strings.settingsCategoryAbout,
      subtitle: strings.settingsAboutSubtitle,
      children: [
        SettingsSectionCard(
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: palette.surface2,
                  borderRadius: CompozyRadius.input,
                  border: Border.all(color: palette.line, width: 1),
                ),
                child: Center(
                  child: Image.asset(
                    'assets/brand/compozy_mark.png',
                    width: 26,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'compozy-app',
                  key: const Key('settings_about_app_name'),
                  style: TextStyle(
                    color: palette.fgStrong,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
            ],
          ),
        ),
        SettingsSectionCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(
            children: [
              _AboutRow(
                label: strings.settingsAboutVersion,
                child: Text(
                  'v$kAppVersion · $kAppStage',
                  key: const Key('settings_about_version'),
                  style: TextStyle(
                    color: palette.fgStrong,
                    fontFamily: 'monospace',
                    fontSize: 12,
                  ),
                ),
              ),
              Divider(height: 1, thickness: 1, color: palette.lineSoft),
              _AboutRow(
                label: strings.settingsAboutLicense,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'MIT',
                      key: const Key('settings_about_license'),
                      style: TextStyle(
                        color: palette.fgStrong,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      strings.settingsAboutLicenseNote,
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        color: palette.subtle,
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, thickness: 1, color: palette.lineSoft),
              _AboutRow(
                label: strings.settingsAboutRepository,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Flexible(
                      child: SelectableText(
                        repositoryUrl,
                        key: const Key('settings_about_repository'),
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        style: TextStyle(
                          color: palette.fg,
                          fontFamily: 'monospace',
                          fontSize: 11,
                        ),
                      ),
                    ),
                    IconButton(
                      key: const Key('settings_about_copy_repository'),
                      constraints: const BoxConstraints(
                        minWidth: 40,
                        minHeight: 40,
                      ),
                      tooltip: strings.settingsAboutCopyLink,
                      icon: Icon(
                        Icons.copy_rounded,
                        size: 15,
                        color: palette.muted,
                      ),
                      onPressed: () => _copyRepositoryLink(context),
                    ),
                  ],
                ),
              ),
              if (reportedVersion != null && reportedVersion.isNotEmpty) ...[
                Divider(height: 1, thickness: 1, color: palette.lineSoft),
                _AboutRow(
                  label: strings.settingsAboutDaemonVersion,
                  child: Text(
                    'v$reportedVersion',
                    key: const Key('settings_about_daemon_version'),
                    style: TextStyle(
                      color: palette.fgStrong,
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Label on the left, value on the right, aligned to the top.
class _AboutRow extends StatelessWidget {
  final String label;
  final Widget child;

  const _AboutRow({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: Text(
                label,
                style: TextStyle(
                  color: palette.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: Align(alignment: Alignment.centerRight, child: child),
            ),
          ],
        ),
      ),
    );
  }
}
