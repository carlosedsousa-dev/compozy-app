import 'package:compozy_app/core/theme/compozy_theme.dart';
import 'package:compozy_app/features/sessions/domain/models/clarification.dart';
import 'package:compozy_app/features/sessions/presentation/widgets/clarification_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final now = DateTime(2026, 11, 29, 12, 0);

  Clarification buildClarification({
    String requestId = 'req-1',
    String agentName = 'designer',
    String question = 'Which environment should I deploy to?',
    List<String> choices = const ['staging', 'production'],
    DateTime? deadline,
  }) {
    return Clarification(
      requestId: requestId,
      sessionId: 'sess-1',
      agentName: agentName,
      question: question,
      choices: choices,
      askedAt: now.subtract(const Duration(minutes: 2)),
      deadline: deadline,
    );
  }

  Future<void> pumpCard(
    WidgetTester tester,
    Clarification clarification, {
    bool isSubmitting = false,
    String? errorMessage,
    ThemeData? theme,
    void Function({int? choiceIndex, String? text})? onSubmit,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: theme ?? CompozyTheme.darkTheme,
        home: Scaffold(
          body: ClarificationCard(
            clarification: clarification,
            isSubmitting: isSubmitting,
            errorMessage: errorMessage,
            onSubmit: onSubmit,
            now: () => now,
          ),
        ),
      ),
    );
  }

  group('ClarificationCard', () {
    testWidgets('renders agent, question, choices and deadline', (tester) async {
      await pumpCard(
        tester,
        buildClarification(
          deadline: now.add(const Duration(minutes: 8)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('designer is asking'), findsOneWidget);
      expect(
        find.text('Which environment should I deploy to?'),
        findsOneWidget,
      );
      expect(find.text('staging'), findsOneWidget);
      expect(find.text('production'), findsOneWidget);
      expect(find.textContaining('By '), findsOneWidget);
      expect(find.byKey(const Key('clarification_submit_req-1')), findsOneWidget);
    });

    testWidgets('submits the selected choice index', (tester) async {
      int? submittedChoice;
      String? submittedText;
      await pumpCard(
        tester,
        buildClarification(),
        onSubmit: ({int? choiceIndex, String? text}) {
          submittedChoice = choiceIndex;
          submittedText = text;
        },
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('clarification_choice_req-1_1')),
      );
      await tester.pump();

      await tester.tap(find.byKey(const Key('clarification_submit_req-1')));
      await tester.pump();

      expect(submittedChoice, equals(1));
      expect(submittedText, isNull);
    });

    testWidgets('free-text answers submit text when no choices exist', (tester) async {
      int? submittedChoice;
      String? submittedText;
      await pumpCard(
        tester,
        buildClarification(choices: const [], question: 'Anything else?'),
        onSubmit: ({int? choiceIndex, String? text}) {
          submittedChoice = choiceIndex;
          submittedText = text;
        },
      );
      await tester.pumpAndSettle();

      expect(find.text('Type your answer...'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('clarification_text_field_req-1')),
        '  Use the staging cluster  ',
      );
      await tester.pump();

      await tester.tap(find.byKey(const Key('clarification_submit_req-1')));
      await tester.pump();

      expect(submittedText, equals('Use the staging cluster'));
      expect(submittedChoice, isNull);
    });

    testWidgets('typed text overrides a previously selected choice', (tester) async {
      int? submittedChoice;
      String? submittedText;
      await pumpCard(
        tester,
        buildClarification(choices: const []),
        onSubmit: ({int? choiceIndex, String? text}) {
          submittedChoice = choiceIndex;
          submittedText = text;
        },
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('clarification_text_field_req-1')),
        'Somewhere else',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('clarification_submit_req-1')));
      await tester.pump();

      expect(submittedText, equals('Somewhere else'));
      expect(submittedChoice, isNull);
    });

    testWidgets('other answer reveals the field and submits free text beside choices', (
      tester,
    ) async {
      int? submittedChoice;
      String? submittedText;
      await pumpCard(
        tester,
        buildClarification(),
        onSubmit: ({int? choiceIndex, String? text}) {
          submittedChoice = choiceIndex;
          submittedText = text;
        },
      );
      await tester.pumpAndSettle();

      // Compact by default: the choices stand alone.
      expect(
        find.byKey(const Key('clarification_text_field_req-1')),
        findsNothing,
      );
      expect(
        find.byKey(const Key('clarification_other_toggle_req-1')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('clarification_other_toggle_req-1')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('clarification_text_field_req-1')),
        findsOneWidget,
      );
      // The choices stay reachable while the free-text field is open.
      expect(find.text('staging'), findsOneWidget);
      expect(find.text('Hide answer field'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('clarification_text_field_req-1')),
        '  A dedicated cluster  ',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('clarification_submit_req-1')));
      await tester.pump();

      expect(submittedText, equals('A dedicated cluster'));
      expect(submittedChoice, isNull);
    });

    testWidgets('collapsing other answer keeps the typed draft out of the submission', (
      tester,
    ) async {
      var submissions = 0;
      await pumpCard(
        tester,
        buildClarification(),
        onSubmit: ({int? choiceIndex, String? text}) => submissions++,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('clarification_other_toggle_req-1')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('clarification_text_field_req-1')),
        'Draft only',
      );
      await tester.pump();

      await tester.tap(find.byKey(const Key('clarification_other_toggle_req-1')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('clarification_text_field_req-1')),
        findsNothing,
      );
      // A hidden draft alone cannot be submitted.
      final submit = tester.widget<InkWell>(
        find.byKey(const Key('clarification_submit_req-1')),
      );
      expect(submit.onTap, isNull);
      expect(submissions, equals(0));
    });

    testWidgets('sends the choice and the other answer together when both are present', (
      tester,
    ) async {
      int? submittedChoice;
      String? submittedText;
      await pumpCard(
        tester,
        buildClarification(),
        onSubmit: ({int? choiceIndex, String? text}) {
          submittedChoice = choiceIndex;
          submittedText = text;
        },
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('clarification_choice_req-1_0')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('clarification_other_toggle_req-1')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('clarification_text_field_req-1')),
        'But not us-east-1',
      );
      await tester.pump();

      await tester.tap(find.byKey(const Key('clarification_submit_req-1')));
      await tester.pump();

      expect(submittedChoice, equals(0));
      expect(submittedText, equals('But not us-east-1'));
    });

    testWidgets('expired questions keep the other answer affordance disabled', (
      tester,
    ) async {
      await pumpCard(
        tester,
        buildClarification(deadline: now.subtract(const Duration(minutes: 1))),
      );
      await tester.pumpAndSettle();

      final toggle = tester.widget<InkWell>(
        find.byKey(const Key('clarification_other_toggle_req-1')),
      );
      expect(toggle.onTap, isNull);
      expect(
        find.byKey(const Key('clarification_text_field_req-1')),
        findsNothing,
      );
    });

    testWidgets('expired questions are labelled and cannot submit', (tester) async {
      var submissions = 0;
      await pumpCard(
        tester,
        buildClarification(deadline: now.subtract(const Duration(minutes: 1))),
        onSubmit: ({int? choiceIndex, String? text}) => submissions++,
      );
      await tester.pumpAndSettle();

      expect(find.text('Expired'), findsOneWidget);
      expect(
        find.text(
          'The deadline passed. This question can no longer be answered.',
        ),
        findsOneWidget,
      );

      final submit = tester.widget<InkWell>(
        find.byKey(const Key('clarification_submit_req-1')),
      );
      expect(submit.onTap, isNull);
      final choice = tester.widget<InkWell>(
        find.byKey(const Key('clarification_choice_req-1_0')),
      );
      expect(choice.onTap, isNull);

      await tester.tap(find.byKey(const Key('clarification_submit_req-1')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('clarification_choice_req-1_0')));
      await tester.pump();

      expect(submissions, equals(0));
    });

    testWidgets('renders an inline failure and stays actionable', (tester) async {
      await pumpCard(
        tester,
        buildClarification(),
        errorMessage: 'Couldn\'t send your answer: daemon offline',
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('clarification_error_req-1')),
        findsOneWidget,
      );
      expect(
        find.text('Couldn\'t send your answer: daemon offline'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('clarification_choice_req-1_0')));
      await tester.pump();
      final submit = tester.widget<InkWell>(
        find.byKey(const Key('clarification_submit_req-1')),
      );
      expect(submit.onTap, isNotNull);
    });

    testWidgets('renders at 320dp width in both themes without overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final theme in [CompozyTheme.darkTheme, CompozyTheme.lightTheme]) {
        await pumpCard(
          tester,
          buildClarification(
            question:
                'Which environment and region should I deploy this build to right now?',
            deadline: now.add(const Duration(minutes: 8)),
          ),
          theme: theme,
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('staging'), findsOneWidget);
        expect(
          find.byKey(const Key('clarification_submit_req-1')),
          findsOneWidget,
        );
      }
    });

    testWidgets('disables controls while the answer is in flight', (tester) async {
      var submissions = 0;
      await pumpCard(
        tester,
        buildClarification(),
        isSubmitting: true,
        onSubmit: ({int? choiceIndex, String? text}) => submissions++,
      );
      await tester.pump();

      expect(find.text('Sending...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.tap(find.byKey(const Key('clarification_submit_req-1')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('clarification_choice_req-1_0')));
      await tester.pump();

      expect(submissions, equals(0));
    });
  });
}
