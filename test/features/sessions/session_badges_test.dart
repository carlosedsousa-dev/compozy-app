import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:compozy_app/core/theme/compozy_theme.dart';
import 'package:compozy_app/features/sessions/presentation/widgets/session_badges.dart';

void main() {
  group('session state badges', () {
    test('lifecycle states never require user attention', () {
      for (final state in ['starting', 'active', 'stopping', 'stopped']) {
        expect(
          isSessionAwaitingUser(state),
          isFalse,
          reason: '$state is a lifecycle state, not an attention signal',
        );
      }
    });

    test('attention signals reported by the daemon require user attention', () {
      for (final state in [
        'waiting-for-input',
        'waiting-for-auth',
        'needs-attention',
        'waiting',
        'blocked',
      ]) {
        expect(isSessionAwaitingUser(state), isTrue, reason: state);
      }
    });

    testWidgets('starting and stopping render a neutral badge with the raw label',
        (tester) async {
      final palette = CompozyTheme.darkTheme.extension<CompozyPalette>()!;

      for (final state in ['starting', 'stopping']) {
        await tester.pumpWidget(
          MaterialApp(
            theme: CompozyTheme.darkTheme,
            home: Scaffold(body: StateBadge(state: state)),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(Key('session_state_badge_$state')), findsOneWidget);
        expect(find.text(state), findsOneWidget);

        // Neutral styling: the dot uses the subtle token, not accent/success.
        final dot = tester.widget<Container>(
          find
              .descendant(
                of: find.byKey(Key('session_state_badge_$state')),
                matching: find.byType(Container),
              )
              .last,
        );
        final decoration = dot.decoration! as BoxDecoration;
        expect(decoration.color, equals(palette.subtle));
      }
    });
  });
}
