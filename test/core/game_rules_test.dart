import 'package:flutter_test/flutter_test.dart';
import 'package:game_knife_throw/config/level_params.dart';
import 'package:game_knife_throw/core/game_rules.dart';
import 'package:game_knife_throw/core/game_state.dart';
import 'package:game_knife_throw/core/level_generator.dart';

void main() {
  const rules = KnifeRules();
  const gen = KnifeLevelGenerator();

  KnifeState fresh({int phase = 1}) {
    return gen.generate(KnifeLevelParams.fromPhase(phase));
  }

  group('KnifeRules.applyMove', () {
    test('first throw on phase 1 always sticks (no pre-stuck)', () {
      final s = fresh();
      final next = rules.applyMove(s, 90);
      expect(next.lastThrowSucceeded, isTrue);
      expect(next.score, 1);
      expect(next.stuckAngles, contains(90.0));
      expect(next.knivesRemaining, s.knivesRemaining - 1);
      expect(next.isOver, isFalse);
    });

    test('throw at the same angle twice → collision → game over', () {
      final s1 = rules.applyMove(fresh(), 100);
      final s2 = rules.applyMove(s1, 100);
      expect(s2.lastThrowSucceeded, isFalse);
      expect(s2.isOver, isTrue);
      expect(s2.isWon, isFalse);
      expect(s2.score, s1.score);
    });

    test('throws within tolerance also collide', () {
      final s1 = rules.applyMove(fresh(), 50);
      final s2 = rules.applyMove(s1, 55);
      expect(s2.isOver, isTrue);
      expect(s2.isWon, isFalse);
    });

    test('throws beyond tolerance succeed', () {
      final s1 = rules.applyMove(fresh(), 50);
      final s2 = rules.applyMove(s1, 90);
      expect(s2.isOver, isFalse);
      expect(s2.score, 2);
      expect(s2.stuckAngles, containsAll(<double>[50, 90]));
    });

    test('finishing all knives marks isWon=true', () {
      var s = fresh();
      final total = s.knivesRemaining;
      var angle = 0.0;
      for (var i = 0; i < total; i++) {
        s = rules.applyMove(s, angle);
        angle = (angle + 40) % 360;
      }
      expect(s.isOver, isTrue);
      expect(s.isWon, isTrue);
      expect(s.knivesRemaining, 0);
    });

    test('after game over moves are ignored', () {
      var s = rules.applyMove(fresh(), 0);
      s = rules.applyMove(s, 0); // collision → over
      final s3 = rules.applyMove(s, 90);
      expect(identical(s, s3), isTrue);
    });

    test('angle normalization wraps negatives and >360', () {
      final s1 = rules.applyMove(fresh(), -30);
      final s2 = rules.applyMove(s1, 330);
      expect(s2.isOver, isTrue);
      expect(s2.isWon, isFalse);
    });

    test('isLegal mirrors isOver state', () {
      final s = fresh();
      expect(rules.isLegal(s, 0), isTrue);
      var x = rules.applyMove(s, 0);
      x = rules.applyMove(x, 0);
      expect(rules.isLegal(x, 0), isFalse);
    });
  });

  group('KnifeLevelGenerator', () {
    test('phase 1 has zero pre-stuck and required = 5', () {
      final s = fresh();
      expect(s.stuckAngles, isEmpty);
      expect(s.knivesRemaining, 5);
      expect(s.phase, 1);
    });

    test('higher phases place pre-stuck knives', () {
      final s = fresh(phase: 6);
      expect(s.stuckAngles.length, greaterThan(0));
    });

    test('validateSolvable holds for phases 1..30', () {
      for (var p = 1; p <= 30; p++) {
        final s = fresh(phase: p);
        expect(gen.validateSolvable(s), isTrue,
            reason: 'phase $p must be solvable');
      }
    });

    test('generate is deterministic given (phase, seed)', () {
      final a = gen.generate(KnifeLevelParams.fromPhase(7));
      final b = gen.generate(KnifeLevelParams.fromPhase(7));
      expect(a.stuckAngles, equals(b.stuckAngles));
      expect(a.knivesRemaining, b.knivesRemaining);
    });
  });

  group('KnifeLevelParams.fromPhase', () {
    test('caps knives at 12', () {
      final p = KnifeLevelParams.fromPhase(50);
      expect(p.knivesRequired, 12);
    });

    test('phase 1 has trivial difficulty', () {
      final p = KnifeLevelParams.fromPhase(1);
      expect(p.preStuckKnives, 0);
      expect(p.flipsDirection, isFalse);
    });

    test('equality / hashCode work', () {
      expect(
        KnifeLevelParams.fromPhase(3),
        equals(KnifeLevelParams.fromPhase(3)),
      );
      expect(
        KnifeLevelParams.fromPhase(3).hashCode,
        equals(KnifeLevelParams.fromPhase(3).hashCode),
      );
    });
  });
}
