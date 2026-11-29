import 'dart:async';

import 'package:compozy_app/core/network/api_exceptions.dart';
import 'package:compozy_app/features/sessions/data/session_repository_impl.dart';
import 'package:compozy_app/features/sessions/domain/models/clarification.dart';
import 'package:compozy_app/features/sessions/domain/models/session.dart';
import 'package:compozy_app/features/sessions/domain/models/turn.dart';
import 'package:compozy_app/features/sessions/domain/repositories/session_repository.dart';
import 'package:compozy_app/features/sessions/presentation/session_chat_screen.dart';
import 'package:compozy_app/features/sessions/presentation/widgets/approval_card.dart';
import 'package:compozy_app/features/sessions/presentation/widgets/clarification_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _ClarificationRepository implements SessionRepository {
  _ClarificationRepository({List<Clarification>? clarifications})
      : clarifications = clarifications ?? [];

  List<Clarification> clarifications;
  int fetchCalls = 0;
  int answerCalls = 0;
  String? lastRequestId;
  int? lastChoiceIndex;
  String? lastText;
  String? lastWorkspaceId;
  Object? answerError;
  Completer<void>? answerGate;
  Object? approvalError;
  bool? lastApprovalDecision;

  @override
  Future<List<Session>> getSessions({String? state, int? limit}) async => [];

  @override
  Future<Session> getSession(String sessionId) async =>
      throw UnimplementedError();

  @override
  Future<List<Turn>> getSessionHistory(String sessionId, {int? limit}) async =>
      const [];

  @override
  Future<void> sendPrompt(
    String sessionId,
    String message, {
    String? workspaceId,
  }) async {}

  @override
  Future<void> respondToApproval(
    String sessionId, {
    required bool approved,
    String? approvalId,
    String? workspaceId,
  }) async {
    lastApprovalDecision = approved;
    if (approvalError != null) throw approvalError!;
  }

  @override
  Future<List<Clarification>> fetchClarifications(
    String sessionId, {
    String? workspaceId,
  }) async {
    fetchCalls++;
    return clarifications;
  }

  @override
  Future<void> answerClarification(
    String sessionId,
    String requestId, {
    int? choiceIndex,
    String? text,
    String? workspaceId,
  }) async {
    answerCalls++;
    lastRequestId = requestId;
    lastChoiceIndex = choiceIndex;
    lastText = text;
    lastWorkspaceId = workspaceId;
    final gate = answerGate;
    if (gate != null) await gate.future;
    if (answerError != null) throw answerError!;
  }
}

void main() {
  final testSession = Session(
    id: 'sess-clar',
    name: 'Clarification Session',
    agent: 'designer',
    state: 'active',
    workspaceId: 'ws_demo',
    createdAt: DateTime.now().subtract(const Duration(minutes: 20)),
    updatedAt: DateTime.now(),
  );

  Clarification buildClarification({
    String requestId = 'req-1',
    List<String> choices = const ['staging', 'production'],
    DateTime? deadline,
    String question = 'Which environment should I deploy to?',
  }) {
    return Clarification(
      requestId: requestId,
      sessionId: testSession.id,
      agentName: 'designer',
      question: question,
      choices: choices,
      askedAt: DateTime.now().subtract(const Duration(minutes: 1)),
      deadline: deadline ?? DateTime.now().add(const Duration(minutes: 10)),
    );
  }

  Future<void> pumpChat(
    WidgetTester tester,
    _ClarificationRepository repository, {
    Stream<SessionStreamEvent>? stream,
  }) async {
    // A realistic phone viewport keeps the docked panel fully visible.
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionRepositoryProvider.overrideWithValue(repository),
          sessionStreamProvider(testSession.id).overrideWith(
            (ref) => stream ?? Stream<SessionStreamEvent>.empty(),
          ),
        ],
        child: MaterialApp(home: SessionChatScreen(session: testSession)),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('SessionChatScreen clarifications', () {
    testWidgets('fetches on open and renders the pending question card', (tester) async {
      final repository = _ClarificationRepository(
        clarifications: [buildClarification()],
      );

      await pumpChat(tester, repository);

      expect(repository.fetchCalls, equals(1));
      expect(find.byKey(const Key('clarifications_panel')), findsOneWidget);
      expect(find.byType(ClarificationCard), findsOneWidget);
      expect(
        find.text('Which environment should I deploy to?'),
        findsOneWidget,
      );
      expect(find.text('staging'), findsOneWidget);
      expect(find.text('production'), findsOneWidget);
    });

    testWidgets('answers with the selected choice through the workspace-scoped repository call', (tester) async {
      final repository = _ClarificationRepository(
        clarifications: [buildClarification()],
      );

      await pumpChat(tester, repository);

      await tester.tap(find.byKey(const Key('clarification_choice_req-1_1')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('clarification_submit_req-1')));
      await tester.pumpAndSettle();

      expect(repository.answerCalls, equals(1));
      expect(repository.lastRequestId, equals('req-1'));
      expect(repository.lastChoiceIndex, equals(1));
      expect(repository.lastText, isNull);
      expect(repository.lastWorkspaceId, equals('ws_demo'));

      // The daemon is refetched after answering and the answered card is gone.
      expect(repository.fetchCalls, greaterThanOrEqualTo(2));
      expect(find.byType(ClarificationCard), findsNothing);
      expect(find.text('Answer sent to designer.'), findsOneWidget);
    });

    testWidgets('answers with free text when the question has no choices', (tester) async {
      final repository = _ClarificationRepository(
        clarifications: [
          buildClarification(
            choices: const [],
            question: 'Anything else I should know?',
          ),
        ],
      );

      await pumpChat(tester, repository);

      await tester.enterText(
        find.byKey(const Key('clarification_text_field_req-1')),
        'Use the staging cluster',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('clarification_submit_req-1')));
      await tester.pumpAndSettle();

      expect(repository.answerCalls, equals(1));
      expect(repository.lastText, equals('Use the staging cluster'));
      expect(repository.lastChoiceIndex, isNull);
    });

    testWidgets('expired questions render disabled and never POST', (tester) async {
      final repository = _ClarificationRepository(
        clarifications: [
          buildClarification(
            deadline: DateTime.now().subtract(const Duration(minutes: 2)),
          ),
        ],
      );

      await pumpChat(tester, repository);

      expect(find.text('Expired'), findsOneWidget);

      await tester.tap(find.byKey(const Key('clarification_choice_req-1_0')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('clarification_submit_req-1')));
      await tester.pumpAndSettle();

      expect(repository.answerCalls, equals(0));
    });

    testWidgets('surfaces an inline failure, keeps the card actionable and never shows success', (tester) async {
      final repository = _ClarificationRepository(
        clarifications: [buildClarification()],
      )..answerError = CompozyServerException(message: 'daemon rejected it');

      await pumpChat(tester, repository);

      await tester.tap(find.byKey(const Key('clarification_choice_req-1_0')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('clarification_submit_req-1')));
      await tester.pumpAndSettle();

      expect(repository.answerCalls, equals(1));
      expect(
        find.byKey(const Key('clarification_error_req-1')),
        findsOneWidget,
      );
      expect(
        find.textContaining('Couldn\'t send your answer'),
        findsOneWidget,
      );
      expect(find.text('Answer sent to designer.'), findsNothing);
      expect(find.byType(ClarificationCard), findsOneWidget);

      // The failure is recoverable: retry the same card.
      repository.answerError = null;
      await tester.tap(find.byKey(const Key('clarification_submit_req-1')));
      await tester.pumpAndSettle();

      expect(repository.answerCalls, equals(2));
      expect(find.byType(ClarificationCard), findsNothing);
      expect(find.text('Answer sent to designer.'), findsOneWidget);
    });

    testWidgets('does not double-submit while the answer is in flight', (tester) async {
      final gate = Completer<void>();
      final repository = _ClarificationRepository(
        clarifications: [buildClarification()],
      )..answerGate = gate;

      await pumpChat(tester, repository);

      await tester.tap(find.byKey(const Key('clarification_choice_req-1_0')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('clarification_submit_req-1')));
      await tester.pump();

      // Second tap while still in flight must not enqueue another request.
      await tester.tap(find.byKey(const Key('clarification_submit_req-1')));
      await tester.pump();

      expect(repository.answerCalls, equals(1));
      expect(find.text('Sending...'), findsOneWidget);

      gate.complete();
      await tester.pumpAndSettle();

      expect(repository.answerCalls, equals(1));
      expect(find.byType(ClarificationCard), findsNothing);
    });

    testWidgets('approval failures surface and never claim success', (tester) async {
      final streamController =
          StreamController<SessionStreamEvent>.broadcast();
      addTearDown(streamController.close);

      final repository = _ClarificationRepository()
        ..approvalError = CompozyServerException(message: 'approval offline');

      await pumpChat(tester, repository, stream: streamController.stream);

      streamController.add(
        const SessionApprovalRequestEvent(
          toolName: 'shell_exec',
          description: 'Run the verification script',
          approvalId: 'appr-1',
          sessionId: 'sess-clar',
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      expect(find.byType(ApprovalCard), findsOneWidget);

      await tester.tap(find.byKey(const Key('approval_card_approve_button')));
      await tester.pumpAndSettle();

      expect(repository.lastApprovalDecision, isTrue);
      expect(find.byKey(const Key('approval_card_error')), findsOneWidget);
      expect(
        find.textContaining('Couldn\'t submit the approval'),
        findsOneWidget,
      );
      expect(find.text('Tool execution approved.'), findsNothing);
      // The card stays on screen so the user can try again.
      expect(find.byType(ApprovalCard), findsOneWidget);
    });
  });
}
