import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:compozy_app/core/i18n/app_strings.dart';
import 'package:compozy_app/core/theme/compozy_theme.dart';
import 'package:compozy_app/features/onboarding/presentation/onboarding_screen.dart';

Widget _host(
  Widget child, {
  Locale? locale,
  TextScaler textScaler = TextScaler.noScaling,
}) {
  return MaterialApp(
    theme: CompozyTheme.darkTheme,
    locale: locale,
    supportedLocales: supportedAppLocales,
    localizationsDelegates: const [
      ...GlobalMaterialLocalizations.delegates,
      AppStrings.delegate,
    ],
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: textScaler),
        child: child,
      ),
    ),
  );
}

void _useViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Every string currently on screen, so copy can be checked as rendered.
Iterable<String> _renderedTexts(WidgetTester tester) {
  return tester
      .widgetList<Text>(find.byType(Text))
      .map((text) => text.data ?? text.textSpan?.toPlainText() ?? '');
}

const List<String> _forbiddenWords = <String>[
  'localhost',
  '10.0.2.2',
  '127.0.0.1',
  'emulator',
  'emulador',
];

void _expectNoForbiddenCopy(WidgetTester tester) {
  for (final text in _renderedTexts(tester)) {
    final lowered = text.toLowerCase();
    for (final word in _forbiddenWords) {
      expect(
        lowered.contains(word),
        isFalse,
        reason: 'Rendered copy must not mention "$word" (found: "$text")',
      );
    }
  }
}

Future<void> _start(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('onboarding_start')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('welcome shows the brand mark and a single Start action',
      (tester) async {
    _useViewport(tester, const Size(400, 800));
    var finished = false;

    await tester.pumpWidget(
      _host(OnboardingScreen(onFinished: () => finished = true)),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('onboarding_screen')), findsOneWidget);
    expect(find.byKey(const Key('onboarding_welcome')), findsOneWidget);
    expect(find.text('Welcome to CompozyOS'), findsOneWidget);

    final mark = find.byKey(const Key('onboarding_brand_mark'));
    expect(mark, findsOneWidget);
    final image = tester.widget<Image>(
      find.descendant(of: mark, matching: find.byType(Image)),
    );
    expect(
      (image.image as AssetImage).assetName,
      'assets/brand/compozy_mark.png',
    );

    // One primary action and nothing else: no carousel, no skip.
    expect(find.byKey(const Key('onboarding_start')), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
    expect(find.text('Skip'), findsNothing);
    expect(find.text('Next'), findsNothing);
    expect(find.byKey(const Key('onboarding_guide')), findsNothing);
    expect(finished, isFalse);
    _expectNoForbiddenCopy(tester);
  });

  testWidgets('Start opens the guide with the three connection steps in order',
      (tester) async {
    _useViewport(tester, const Size(400, 800));
    var finished = false;

    await tester.pumpWidget(
      _host(OnboardingScreen(onFinished: () => finished = true)),
    );
    await tester.pumpAndSettle();

    await _start(tester);

    expect(find.byKey(const Key('onboarding_welcome')), findsNothing);
    expect(find.byKey(const Key('onboarding_guide')), findsOneWidget);
    expect(find.text('Connect to CompozyOS'), findsOneWidget);
    expect(find.text('Open CompozyOS'), findsOneWidget);
    expect(find.text('Copy the daemon address'), findsOneWidget);
    expect(find.text('Paste it and connect'), findsOneWidget);

    // The guide explains the real order, not a feature tour.
    final first = tester.getTopLeft(find.byKey(const Key('onboarding_guide_step_1')));
    final second = tester.getTopLeft(find.byKey(const Key('onboarding_guide_step_2')));
    final third = tester.getTopLeft(find.byKey(const Key('onboarding_guide_step_3')));
    expect(first.dy, lessThan(second.dy));
    expect(second.dy, lessThan(third.dy));

    expect(find.byKey(const Key('onboarding_finish')), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(finished, isFalse);
    _expectNoForbiddenCopy(tester);
  });

  testWidgets('guide copy stays free of local host and emulator advice',
      (tester) async {
    _useViewport(tester, const Size(400, 800));

    await tester.pumpWidget(_host(OnboardingScreen(onFinished: () {})));
    await tester.pumpAndSettle();
    await _start(tester);

    final copy = _renderedTexts(tester).join('\n').toLowerCase();
    expect(copy, isNot(contains('lan')));
    expect(copy, isNot(contains('port')));
    _expectNoForbiddenCopy(tester);
  });

  testWidgets('finishing the guide reports completion', (tester) async {
    _useViewport(tester, const Size(400, 800));
    var finished = false;

    await tester.pumpWidget(
      _host(OnboardingScreen(onFinished: () => finished = true)),
    );
    await tester.pumpAndSettle();
    await _start(tester);

    await tester.tap(find.byKey(const Key('onboarding_finish')));
    await tester.pumpAndSettle();

    expect(finished, isTrue);
  });

  testWidgets('the guide can step back to the welcome screen', (tester) async {
    _useViewport(tester, const Size(400, 800));

    await tester.pumpWidget(_host(OnboardingScreen(onFinished: () {})));
    await tester.pumpAndSettle();
    await _start(tester);

    await tester.tap(find.byKey(const Key('onboarding_guide_back')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('onboarding_welcome')), findsOneWidget);
    expect(find.byKey(const Key('onboarding_start')), findsOneWidget);
  });

  testWidgets('replay mode opens the guide and closes instead of continuing',
      (tester) async {
    _useViewport(tester, const Size(400, 800));
    var finished = false;

    await tester.pumpWidget(
      _host(OnboardingScreen(replay: true, onFinished: () => finished = true)),
    );
    await tester.pumpAndSettle();

    // Straight to the guide: no welcome step on replay.
    expect(find.byKey(const Key('onboarding_welcome')), findsNothing);
    expect(find.byKey(const Key('onboarding_guide')), findsOneWidget);
    expect(find.text('How to connect'), findsNothing);
    expect(find.text('Done'), findsOneWidget);
    expect(find.text('Start'), findsNothing);

    await tester.tap(find.byKey(const Key('onboarding_close')));
    await tester.pumpAndSettle();
    expect(finished, isTrue);
  });

  testWidgets('renders in pt-BR', (tester) async {
    _useViewport(tester, const Size(400, 800));

    await tester.pumpWidget(
      _host(
        OnboardingScreen(onFinished: () {}),
        locale: const Locale('pt', 'BR'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bem-vindo ao CompozyOS'), findsOneWidget);
    expect(find.text('Começar'), findsOneWidget);
    expect(find.text('Start'), findsNothing);

    await _start(tester);
    expect(find.text('Conectar ao CompozyOS'), findsOneWidget);
    expect(find.text('Copie o endereço do daemon'), findsOneWidget);
    expect(find.text('Continuar'), findsOneWidget);
  });

  testWidgets('survives a 320dp viewport with 2x text scale without overflow',
      (tester) async {
    _useViewport(tester, const Size(320, 568));

    await tester.pumpWidget(
      _host(
        OnboardingScreen(onFinished: () {}),
        textScaler: const TextScaler.linear(2),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.byKey(const Key('onboarding_start')));
    await _start(tester);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.byKey(const Key('onboarding_finish')));
    expect(tester.takeException(), isNull);
  });
}
