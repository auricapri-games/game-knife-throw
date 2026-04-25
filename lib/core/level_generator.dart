import 'package:auricapri_engine/auricapri_engine.dart';

import '../config/level_params.dart';
import 'game_rules.dart';
import 'game_state.dart';

/// Builds a fresh Knife Throw state for a given phase.
///
/// Solvability by construction: pre-stuck knives are placed evenly with
/// guaranteed gaps wide enough for [KnifeState.collisionToleranceDeg] *
/// (knivesRequired + 2). If the params ever request an impossible setup,
/// the generator falls back to fewer pre-stuck knives.
class KnifeLevelGenerator
    extends LevelGenerator<KnifeLevelParams, KnifeState> {
  const KnifeLevelGenerator();

  @override
  KnifeState generate(KnifeLevelParams params) {
    final preStuck = _placePreStuck(params);
    return KnifeState(
      phase: params.phase,
      score: params.carryScore,
      movesUsed: 0,
      isOver: false,
      isWon: false,
      stuckAngles: preStuck,
      knivesRemaining: params.knivesRequired,
      knivesThrownThisPhase: 0,
      lastThrowSucceeded: null,
    );
  }

  @override
  bool validateSolvable(KnifeState state) {
    final tol = KnifeState.collisionToleranceDeg * 2;
    final occupied = state.stuckAngles.length * tol;
    final freeArc = 360 - occupied;
    final needed = state.knivesRemaining * tol;
    return freeArc >= needed;
  }

  static List<double> _placePreStuck(KnifeLevelParams params) {
    if (params.preStuckKnives <= 0) return const <double>[];
    final tol = KnifeState.collisionToleranceDeg * 2;
    final maxAllowed =
        ((360 - params.knivesRequired * tol) / tol).floor().clamp(0, 360);
    final n = params.preStuckKnives.clamp(0, maxAllowed);
    final step = 360 / (n + params.knivesRequired);
    final result = <double>[];
    final rng = SeededRandom(params.seed);
    final offset = rng.nextDouble() * step;
    for (var i = 0; i < n; i++) {
      // Distribute pre-stuck across every other slot for a wide initial gap.
      final slot = i * 2;
      result.add(_norm(offset + slot * step));
    }
    return result;
  }

  static double _norm(double a) {
    var v = a % 360;
    if (v < 0) v += 360;
    return v;
  }
}

/// Bundles together the deterministic engine for one match.
class KnifeEngine {
  const KnifeEngine({
    this.generator = const KnifeLevelGenerator(),
    this.rules = const KnifeRules(),
  });

  final KnifeLevelGenerator generator;
  final KnifeRules rules;
}
