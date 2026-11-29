import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings.dart';
import '../../../../core/presentation/compozy_feedback.dart';
import '../../../../core/settings/settings_repository.dart';
import 'widgets/settings_choice_row.dart';
import 'widgets/settings_page_scaffold.dart';
import 'widgets/settings_section.dart';

/// Language override (System / English / pt-BR), unchanged in behaviour but
/// hosted in its own page. The index reads the same persisted setting.
class LanguageSettingsPage extends ConsumerWidget {
  const LanguageSettingsPage({super.key});

  Future<void> _selectLanguage(WidgetRef ref, String? languageCode) async {
    compozyHaptic();
    await ref.read(settingsProvider.notifier).updateLanguageCode(languageCode);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.strings;
    final currentCode = ref.watch(settingsProvider).languageCode;

    return SettingsPageScaffold(
      title: strings.settingsLanguageTitle,
      subtitle: strings.settingsLanguageDescription,
      children: [
        SettingsSectionCard(
          child: Column(
            key: const Key('settings_language_selector'),
            mainAxisSize: MainAxisSize.min,
            children: [
              SettingsChoiceRow(
                key: const Key('language_option_system'),
                label: strings.languageSystem,
                detail: strings.languageSystemDetail,
                isSelected: currentCode == null,
                onTap: () => _selectLanguage(ref, null),
              ),
              const SizedBox(height: 6),
              SettingsChoiceRow(
                key: const Key('language_option_en'),
                label: strings.languageEnglish,
                isSelected: currentCode == 'en',
                onTap: () => _selectLanguage(ref, 'en'),
              ),
              const SizedBox(height: 6),
              SettingsChoiceRow(
                key: const Key('language_option_pt'),
                label: strings.languagePortuguese,
                isSelected: currentCode == 'pt',
                onTap: () => _selectLanguage(ref, 'pt'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
