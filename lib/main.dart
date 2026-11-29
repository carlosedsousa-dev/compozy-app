import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/i18n/app_strings.dart';
import 'core/settings/settings_repository.dart';
import 'core/theme/compozy_theme.dart';
import 'features/onboarding/presentation/launch_gate.dart';

void main() {
  runApp(const ProviderScope(child: CompozyApp()));
}

/// Main Compozy application entry widget.
class CompozyApp extends ConsumerWidget {
  const CompozyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return MaterialApp(
      title: 'Compozy',
      debugShowCheckedModeBanner: false,
      theme: CompozyTheme.lightTheme,
      darkTheme: CompozyTheme.darkTheme,
      themeMode: settings.themeMode,
      // `null` follows the platform locale; an override pins the app locale.
      locale: appLocaleOverride(settings.languageCode),
      supportedLocales: supportedAppLocales,
      localeListResolutionCallback: (locales, supported) =>
          resolveAppLocale(locales?.isNotEmpty == true ? locales!.first : null),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        AppStrings.delegate,
      ],
      home: const AppLaunchGate(),
    );
  }
}

/// Backward compatibility alias.
typedef MyApp = CompozyApp;
