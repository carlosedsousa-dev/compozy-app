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

Future<void> _tapNext(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('onboarding_next')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the first page with skip, next and three indicator dots', (tester) async {
    _useViewport(tester, const Size(400, 800));
    var finished = false;

    await tester.pumpWidget(_host(OnboardingScreen(onFinished: () => finished = true)));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('onboarding_screen')), findsOneWidget);
    expect(find.text('An agent runtime on your machine'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    for (var page = 0; page < OnboardingScreen.pageCount; page++) {
      expect(find.byKey(Key('onboarding_indicator_dot_$page')), findsOneWidget);
    }
    expect(finished, isFalse);
  });

  testWidgets('next advances through all three pages and the last action finishes', (tester) async {
    _useViewport(tester, const Size(400, 800));
    var finished = false;

    await tester.pumpWidget(_host(OnboardingScreen(onFinished: () => finished = true)));
    await tester.pumpAndSettle();

    await _tapNext(tester);
    expect(find.text('What this app does'), findsOneWidget);
    expect(find.text('Sessions'), findsOneWidget);
    expect(find.text('Automations'), findsOneWidget);

    await _tapNext(tester);
    expect(find.text('Connect to your daemon'), findsOneWidget);
    expect(find.textContaining('10.0.2.2'), findsOneWidget);
    expect(find.text('Connect'), findsOneWidget);
    expect(find.text('Next'), findsNothing);

    await tester.tap(find.byKey(const Key('onboarding_next')));
    await tester.pumpAndSettle();
    expect(finished, isTrue);
  });

  testWidgets('skip finishes from the first page', (tester) async {
    _useViewport(tester, const Size(400, 800));
    var finished = false;

    await tester.pumpWidget(_host(OnboardingScreen(onFinished: () => finished = true)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('onboarding_skip')));
    await tester.pumpAndSettle();

    expect(finished, isTrue);
  });

  testWidgets('replay mode closes instead of continuing to the gate', (tester) async {
    _useViewport(tester, const Size(400, 800));
    var finished = false;

    await tester.pumpWidget(
      _host(OnboardingScreen(replay: true, onFinished: () => finished = true)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Close'), findsOneWidget);
    expect(find.text('Skip'), findsNothing);

    await _tapNext(tester);
    await _tapNext(tester);

    expect(find.text('Done'), findsOneWidget);
    expect(find.text('Connect'), findsNothing);

    await tester.tap(find.byKey(const Key('onboarding_next')));
    await tester.pumpAndSettle();
    expect(finished, isTrue);
  });

  testWidgets('page indicator announces the current page', (tester) async {
    _useViewport(tester, const Size(400, 800));
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(_host(OnboardingScreen(onFinished: () {})));
    await tester.pumpAndSettle();

    expect(
      tester.getSemantics(find.byKey(const Key('onboarding_indicator'))).label,
      'Page 1 of 3',
    );

    await _tapNext(tester);

    expect(
      tester.getSemantics(find.byKey(const Key('onboarding_indicator'))).label,
      'Page 2 of 3',
    );

    semantics.dispose();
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

    expect(find.text('Um runtime de agentes na sua máquina'), findsOneWidget);
    expect(find.text('Pular'), findsOneWidget);
    expect(find.text('Próximo'), findsOneWidget);
  });

  testWidgets('survives a 320dp viewport with 2x text scale without overflow', (tester) async {
    _useViewport(tester, const Size(320, 568));

    await tester.pumpWidget(
      _host(
        OnboardingScreen(onFinished: () {}),
        textScaler: const TextScaler.linear(2),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    for (var page = 0; page < OnboardingScreen.pageCount - 1; page++) {
      await _tapNext(tester);
      expect(tester.takeException(), isNull);
    }
  });
}
