import 'package:flutter_test/flutter_test.dart';
import 'package:game_knife_throw/widgets/knife_controller.dart';

void main() {
  group('KnifeController', () {
    test('starts at phase 1 with full knife pool', () {
      final c = KnifeController();
      expect(c.value.phase, 1);
      expect(c.value.knivesRemaining, c.params.knivesRequired);
      expect(c.rotationDeg, 0);
    });

    test('tickRotation rotates the target', () {
      final c = KnifeController()..tickRotation(1000);
      expect(c.rotationDeg, greaterThan(0));
    });

    test('throwKnife on a fresh phase 1 sticks', () {
      final c = KnifeController();
      final outcome = c.throwKnife();
      expect(outcome, anyOf(ThrowOutcome.stuck, ThrowOutcome.phaseCleared));
      expect(c.value.score, 1);
    });

    test('repeated throws without rotation eventually collide', () {
      final c = KnifeController();
      ThrowOutcome last = ThrowOutcome.ignored;
      for (var i = 0; i < 12; i++) {
        last = c.throwKnife();
        if (last == ThrowOutcome.collision) break;
      }
      expect(last, anyOf(ThrowOutcome.collision, ThrowOutcome.phaseCleared));
    });

    test('advanceToNextPhase carries score and resets stuck angles', () {
      final c = KnifeController()..tickRotation(0);
      // simulate finishing the phase
      while (!c.value.isOver) {
        c.tickRotation(40);
        c.throwKnife();
      }
      final scoreBefore = c.value.score;
      c.advanceToNextPhase();
      expect(c.value.phase, 2);
      expect(c.value.score, scoreBefore);
      expect(c.rotationDeg, 0);
    });

    test('restartRun resets to phase 1 with score 0', () {
      final c = KnifeController(startPhase: 5)..throwKnife();
      c.restartRun();
      expect(c.value.phase, 1);
      expect(c.value.score, 0);
    });

    test('throwKnife after game-over is ignored', () {
      final c = KnifeController();
      while (!c.value.isOver) {
        c.throwKnife();
      }
      final outcome = c.throwKnife();
      expect(outcome, ThrowOutcome.ignored);
    });
  });
}
