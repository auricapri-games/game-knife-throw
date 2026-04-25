import 'package:auricapri_engine/auricapri_engine.dart';

import '../config/level_params.dart';
import 'game_state.dart';

/// Pure rules for Knife Throw. A move is the angle (deg, 0..360) at which
/// the knife enters the target.
class KnifeRules extends GameRules<KnifeLevelParams, KnifeState, double> {
  const KnifeRules();

  @override
  KnifeState applyMove(KnifeState state, double move) {
    if (state.isOver) {
      return state;
    }
    final normalized = _normalize(move);
    final hit = _collidesWithExisting(normalized, state.stuckAngles);

    if (hit) {
      return state.copyWith(
        movesUsed: state.movesUsed + 1,
        isOver: true,
        isWon: false,
        lastThrowSucceeded: false,
      );
    }

    final newAngles = <double>[...state.stuckAngles, normalized];
    final remaining = state.knivesRemaining - 1;
    final completed = remaining <= 0;

    return state.copyWith(
      score: state.score + 1,
      movesUsed: state.movesUsed + 1,
      stuckAngles: newAngles,
      knivesRemaining: remaining,
      knivesThrownThisPhase: state.knivesThrownThisPhase + 1,
      isOver: completed,
      isWon: completed,
      lastThrowSucceeded: true,
    );
  }

  @override
  bool isLegal(KnifeState state, double move) => !state.isOver;

  static double _normalize(double a) {
    var v = a % 360;
    if (v < 0) v += 360;
    return v;
  }

  static bool _collidesWithExisting(double angle, List<double> existing) {
    for (final e in existing) {
      if (_angularDistance(angle, e) < KnifeState.collisionToleranceDeg) {
        return true;
      }
    }
    return false;
  }

  static double _angularDistance(double a, double b) {
    final d = (a - b).abs() % 360;
    return d > 180 ? 360 - d : d;
  }
}
