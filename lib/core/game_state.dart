import 'package:auricapri_engine/auricapri_engine.dart';
import 'package:meta/meta.dart';

/// Immutable snapshot of a Knife Throw match.
///
/// `stuckAngles` are degrees on the rotating target, where 0 is the bottom
/// (where new knives stick) at the moment that knife was thrown. Two knives
/// collide when their angle delta is within [collisionToleranceDeg].
///
/// The screen is responsible for the live rotation of the target — the
/// state only knows which target-relative angles are already occupied.
@immutable
class KnifeState extends GameState {
  const KnifeState({
    required super.phase,
    required super.score,
    required super.movesUsed,
    required super.isOver,
    required super.isWon,
    required this.stuckAngles,
    required this.knivesRemaining,
    required this.knivesThrownThisPhase,
    required this.lastThrowSucceeded,
  });

  /// Angles (degrees, 0..360) of every knife stuck in the target.
  final List<double> stuckAngles;

  /// Knives still to throw to clear this phase.
  final int knivesRemaining;

  /// Knives thrown in this phase so far (for UI dots / pacing).
  final int knivesThrownThisPhase;

  /// True if the last applyMove resulted in a hit (used for FX).
  /// Null on the very first state (no throws yet).
  final bool? lastThrowSucceeded;

  /// Per-knife angular footprint on the target.
  static const double collisionToleranceDeg = 12;

  KnifeState copyWith({
    int? phase,
    int? score,
    int? movesUsed,
    bool? isOver,
    bool? isWon,
    List<double>? stuckAngles,
    int? knivesRemaining,
    int? knivesThrownThisPhase,
    bool? lastThrowSucceeded,
  }) {
    return KnifeState(
      phase: phase ?? this.phase,
      score: score ?? this.score,
      movesUsed: movesUsed ?? this.movesUsed,
      isOver: isOver ?? this.isOver,
      isWon: isWon ?? this.isWon,
      stuckAngles: stuckAngles ?? this.stuckAngles,
      knivesRemaining: knivesRemaining ?? this.knivesRemaining,
      knivesThrownThisPhase:
          knivesThrownThisPhase ?? this.knivesThrownThisPhase,
      lastThrowSucceeded: lastThrowSucceeded,
    );
  }
}
