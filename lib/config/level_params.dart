import 'package:auricapri_engine/auricapri_engine.dart';

/// Per-phase parameters for Knife Throw.
///
/// Tuned for: phase 1 trivial (no pre-stuck, slow spin, 5 knives) ramping
/// to phase 20 nasty (5 pre-stuck, fast & flipping spin, 12 knives). Phases
/// continue infinitely beyond — the values just stop ramping.
class KnifeLevelParams extends LevelParams {
  const KnifeLevelParams({
    required super.phase,
    required super.seed,
    required this.knivesRequired,
    required this.preStuckKnives,
    required this.spinSpeedDegPerSec,
    required this.spinDirection,
    required this.flipsDirection,
    required this.flipIntervalMs,
    required this.carryScore,
  });

  /// How many knives the player must successfully stick to clear the phase.
  final int knivesRequired;

  /// Knives already on the target at level start.
  final int preStuckKnives;

  /// Absolute spin speed in degrees per second.
  final double spinSpeedDegPerSec;

  /// +1 = clockwise, -1 = counter-clockwise.
  final int spinDirection;

  /// True if the target periodically flips direction (harder).
  final bool flipsDirection;

  /// Milliseconds between direction flips. Ignored unless [flipsDirection].
  final int flipIntervalMs;

  /// Cumulative score carried over from prior phases.
  final int carryScore;

  /// Build params for [phase] (1-indexed). Pure function of phase + carry.
  factory KnifeLevelParams.fromPhase(
    int phase, {
    int? seed,
    int carryScore = 0,
  }) {
    final p = phase < 1 ? 1 : phase;
    final knives = (5 + (p ~/ 2)).clamp(5, 12);
    final preStuck = (p < 2 ? 0 : (p ~/ 3)).clamp(0, 5);
    final spin = (90 + p * 12.0).clamp(90, 320);
    final dir = p.isOdd ? 1 : -1;
    final flips = p >= 5;
    final flipMs = (3500 - p * 150).clamp(1200, 3500).toInt();
    return KnifeLevelParams(
      phase: p,
      seed: seed ?? p,
      knivesRequired: knives,
      preStuckKnives: preStuck,
      spinSpeedDegPerSec: spin.toDouble(),
      spinDirection: dir,
      flipsDirection: flips,
      flipIntervalMs: flipMs,
      carryScore: carryScore,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is KnifeLevelParams &&
          other.phase == phase &&
          other.seed == seed &&
          other.knivesRequired == knivesRequired &&
          other.preStuckKnives == preStuckKnives &&
          other.spinSpeedDegPerSec == spinSpeedDegPerSec &&
          other.spinDirection == spinDirection &&
          other.flipsDirection == flipsDirection &&
          other.flipIntervalMs == flipIntervalMs &&
          other.carryScore == carryScore;

  @override
  int get hashCode => Object.hash(
        phase,
        seed,
        knivesRequired,
        preStuckKnives,
        spinSpeedDegPerSec,
        spinDirection,
        flipsDirection,
        flipIntervalMs,
        carryScore,
      );
}
