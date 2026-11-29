import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_info.dart';
import '../../../core/i18n/app_strings.dart';
import '../../../core/network/daemon_status.dart';
import '../../../core/presentation/compozy_feedback.dart';
import '../../../core/settings/settings_repository.dart';
import '../../../core/theme/compozy_theme.dart';
import '../../onboarding/presentation/onboarding_screen.dart';
import 'about_settings_page.dart';
import 'appearance_settings_page.dart';
import 'daemon_settings_page.dart';
import 'language_settings_page.dart';

/// Settings index: one row per category; each row opens a subpage.
///
/// The Settings index only reads persisted state or the daemon itself — it
/// never invents a workspace, daemon version, or other value it cannot observe.
class SettingsScreen extends ConsumerWidget {
  final bool? isAndroid;

  const SettingsScreen({super.key, this.isAndroid});

  Future<void> _openCategory(BuildContext context, Widget page) async {
    compozyHaptic();
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => page));
  }

  /// Replays the connection guide used on first run. The guide closes back to
  /// Settings and never clears the remembered "seen once" flag.
  Future<void> _openConnectionGuide(BuildContext context) async {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final strings = context.strings;
    final settings = ref.watch(settingsProvider);
    // Observed, never invented: the row stays hidden while the daemon version
    // is unknown (still loading, unreachable or absent from the payload).
    final daemonVersion = ref.watch(daemonVersionProvider).valueOrNull;

    final categories = <_SettingsCategoryData>[
      _SettingsCategoryData(
        id: 'daemon',
        icon: Icons.dns_outlined,
        title: strings.settingsCategoryDaemon,
        detail: strings.settingsCategoryDaemonDetail,
        value: _baseUrlHost(settings.baseUrl),
        valueIsMonospace: true,
        onTap: () =>
            _openCategory(context, DaemonSettingsPage(isAndroid: isAndroid)),
      ),
      _SettingsCategoryData(
        id: 'appearance',
        icon: Icons.palette_outlined,
        title: strings.appearanceLabel,
        detail: strings.settingsCategoryAppearanceDetail,
        value: _themeLabel(strings, settings.themeMode),
        onTap: () => _openCategory(context, const AppearanceSettingsPage()),
      ),
      _SettingsCategoryData(
        id: 'language',
        icon: Icons.translate,
        title: strings.settingsLanguageTitle,
        detail: strings.settingsCategoryLanguageDetail,
        value: _languageLabel(strings, settings.languageCode),
        onTap: () => _openCategory(context, const LanguageSettingsPage()),
      ),
      _SettingsCategoryData(
        id: 'guide',
        icon: Icons.cable_outlined,
        title: strings.settingsHowToConnectTitle,
        detail: strings.settingsHowToConnectDetail,
        onTap: () => _openConnectionGuide(context),
      ),
      _SettingsCategoryData(
        id: 'about',
        icon: Icons.info_outline,
        title: strings.settingsCategoryAbout,
        detail: strings.settingsCategoryAboutDetail,
        value: 'v$kAppVersion',
        valueIsMonospace: true,
        onTap: () => _openCategory(
          context,
          AboutSettingsPage(daemonVersion: daemonVersion),
        ),
      ),
    ];

    return Scaffold(
      key: const Key('settings_screen'),
      backgroundColor: palette.desk,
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
                      strings.settingsIndexSubtitle,
                      style: TextStyle(
                        color: palette.muted,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      decoration: BoxDecoration(
                        color: palette.card,
                        borderRadius: CompozyRadius.card,
                        border: Border.all(color: palette.line, width: 1),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          for (final category in categories) ...[
                            _SettingsCategoryRow(
                              key: Key('settings_category_${category.id}'),
                              category: category,
                            ),
                            if (category != categories.last)
                              Divider(
                                height: 1,
                                thickness: 1,
                                color: palette.lineSoft,
                              ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Host part of the saved base URL, or `null` when it cannot be parsed.
  static String? _baseUrlHost(String baseUrl) {
    final uri = Uri.tryParse(baseUrl.trim());
    final host = uri?.host.trim() ?? '';
    return host.isEmpty ? null : host;
  }

  static String _themeLabel(AppStrings strings, ThemeMode mode) {
    return switch (mode) {
      ThemeMode.dark => strings.themeDark,
      ThemeMode.light => strings.themeLight,
      ThemeMode.system => strings.themeSystem,
    };
  }

  static String _languageLabel(AppStrings strings, String? languageCode) {
    return switch (languageCode) {
      'en' => strings.languageEnglish,
      'pt' => strings.languagePortuguese,
      _ => strings.languageSystem,
    };
  }
}

/// One navigable category in the Settings index.
class _SettingsCategoryData {
  final String id;
  final IconData icon;
  final String title;
  final String detail;
  final String? value;
  final bool valueIsMonospace;
  final VoidCallback onTap;

  const _SettingsCategoryData({
    required this.id,
    required this.icon,
    required this.title,
    required this.detail,
    required this.onTap,
    this.value,
    this.valueIsMonospace = false,
  });
}

class _SettingsCategoryRow extends StatelessWidget {
  final _SettingsCategoryData category;

  const _SettingsCategoryRow({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final strings = context.strings;
    final value = category.value;

    return Semantics(
      button: true,
      label: strings.settingsOpenCategory(category.title),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: category.onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: palette.surface2,
                      borderRadius: CompozyRadius.input,
                      border: Border.all(color: palette.line, width: 1),
                    ),
                    child: Center(
                      child: Icon(
                        category.icon,
                        size: 17,
                        color: palette.fgStrong,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          category.title,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: palette.fgStrong,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.1,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          category.detail,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: palette.muted,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                        if (value != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: palette.subtle,
                              fontSize: 11,
                              height: 1.4,
                              fontFamily: category.valueIsMonospace
                                  ? 'monospace'
                                  : null,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.chevron_right, size: 20, color: palette.muted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
