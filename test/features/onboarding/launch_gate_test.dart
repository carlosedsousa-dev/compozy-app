import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:compozy_app/core/settings/settings.dart';
import 'package:compozy_app/core/settings/settings_repository.dart';
import 'package:compozy_app/features/connection/presentation/connection_gate.dart';
import 'package:compozy_app/features/connection/presentation/daemon_setup_screen.dart';
import 'package:compozy_app/features/onboarding/presentation/launch_gate.dart';
import 'package:compozy_app/features/onboarding/presentation/onboarding_screen.dart';

class _InMemorySettingsRepository implements SettingsRepository {
  Settings _settings;

  _InMemorySettingsRepository([Settings? initial]) : _settings = initial ?? const Settings();

  @override
  Settings? get cachedSettings => _settings;

  @override
  Future<Settings> loadSettings() async => _settings;

  @override
  Future<Settings> getSettings() async => _settings;

  @override
  Future<void> saveSettings(Settings settings) async {
    _settings = settings;
  }

  @override
  Future<void> updateSettings(Settings settings) async {
    _settings = settings;
  }
}

void main() {
  testWidgets('first launch shows welcome then guide, which persists the seen flag',
      (tester) async {
    final repository = _InMemorySettingsRepository(const Settings());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(repository),
          settingsProvider.overrideWith((ref) => SettingsNotifier(repository)),
        ],
        child: const MaterialApp(home: AppLaunchGate()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.byKey(const Key('onboarding_welcome')), findsOneWidget);
    expect(find.byType(ConnectionGate), findsNothing);

    await tester.tap(find.byKey(const Key('onboarding_start')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('onboarding_guide')), findsOneWidget);
    expect(find.byType(DaemonSetupScreen), findsNothing);

    await tester.tap(find.byKey(const Key('onboarding_finish')));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.byType(DaemonSetupScreen), findsOneWidget);

    final saved = await repository.loadSettings();
    expect(saved.hasSeenOnboarding, isTrue);
  });

  testWidgets('seen flag goes straight to the connection gate', (tester) async {
    final repository = _InMemorySettingsRepository(
      const Settings(hasSeenOnboarding: true),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(repository),
          settingsProvider.overrideWith((ref) => SettingsNotifier(repository)),
        ],
        child: const MaterialApp(home: AppLaunchGate()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.byType(DaemonSetupScreen), findsOneWidget);
  });
}
