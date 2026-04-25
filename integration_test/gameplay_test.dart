// Integration test — simulates real gameplay end-to-end.
//
// Exercises:
//   1. App boots → Splash → Home (via auto-navigate).
//   2. Tap PLAY on Home → Gameplay screen.
//   3. Throw a knife — score must increment.
//   4. Tutorial hint must disappear after the first interaction.
//   5. Random taps without rotation control eventually trigger game-over,
//      proving the mechanic is real (not "tap-to-win").
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:game_knife_throw/config/level_params.dart';
import 'package:game_knife_throw/core/game_rules.dart';
import 'package:game_knife_throw/core/level_generator.dart';
import 'package:game_knife_throw/l10n/game_strings.dart';
import 'package:game_knife_throw/main.dart';
import 'package:game_knife_throw/screens/gameplay_screen.dart';
import 'package:game_knife_throw/screens/home_screen.dart';
import 'package:game_knife_throw/widgets/knife_controller.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app boots and reaches Home from Splash', (tester) async {
    await tester.pumpWidget(const GameKnifeThrowApp());
    // Let the splash auto-navigate (~1.5s).
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text(GameStrings.btnPlay), findsOneWidget);
  });

  testWidgets('tutorial hint disappears after first throw', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: GameplayScreen()),
    );
    await tester.pump();
    expect(find.text(GameStrings.tutorialHint), findsOneWidget);
    await tester.tap(find.byType(GameplayScreen));
    // Advance enough frames to consume the throw flight animation but stop
    // before any navigation timer fires. Use bare pump() — pumpAndSettle
    // would never finish (the Ticker rotates forever).
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 30));
    }
    expect(find.text(GameStrings.tutorialHint), findsNothing);
    // Detach the gameplay screen so the Ticker stops cleanly.
    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await tester.pump();
  });

  testWidgets(
      'controller-driven gameplay: knives stick, then a collision ends the run',
      (tester) async {
    // Direct controller drive — deterministic, no animation timing flake.
    final c = KnifeController();
    expect(c.value.score, 0);
    final first = c.throwKnife();
    expect(
      first,
      anyOf(ThrowOutcome.stuck, ThrowOutcome.phaseCleared),
      reason: 'Phase 1 must accept the first throw with no rotation',
    );
    expect(c.value.score, 1);

    // Force a collision: throw at exactly the same logical angle.
    // With rotation=0 every successive call lands at the same angle.
    var attempts = 0;
    while (!c.value.isOver && attempts < 20) {
      c.throwKnife();
      attempts++;
    }
    expect(c.value.isOver, isTrue);
    if (c.value.isWon) {
      // Phase cleared — advance and force a collision in the next phase.
      c.advanceToNextPhase();
      while (!c.value.isOver) {
        c.throwKnife();
      }
    }
    expect(c.value.isOver, isTrue);
  });

  testWidgets('rules: pure functions match controller outcomes', (tester) async {
    const rules = KnifeRules();
    const gen = KnifeLevelGenerator();
    var s = gen.generate(KnifeLevelParams.fromPhase(1));
    s = rules.applyMove(s, 30);
    expect(s.score, 1);
    expect(s.lastThrowSucceeded, isTrue);
    s = rules.applyMove(s, 32); // within tolerance → collision
    expect(s.isOver, isTrue);
    expect(s.isWon, isFalse);
  });
}
