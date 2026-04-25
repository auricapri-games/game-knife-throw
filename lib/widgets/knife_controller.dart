import 'package:flutter/foundation.dart';

import '../config/level_params.dart';
import '../core/game_state.dart';
import '../core/level_generator.dart';

/// Source of truth for an active match. Listens via [ValueListenable] —
/// screens use [ValueListenableBuilder] to react. No `setState` needed.
///
/// Holds two pieces of state:
///   1. The pure [KnifeState] (immutable, advances via rules.applyMove).
///   2. The continuous target rotation [rotationDeg] (driven by ticker).
///
/// The screen exposes the rotation via this controller so the integration
/// test can pump deterministic frames and inspect angles.
class KnifeController extends ChangeNotifier
    implements ValueListenable<KnifeState> {
  KnifeController({
    KnifeEngine engine = const KnifeEngine(),
    int startPhase = 1,
  })  : _engine = engine,
        _params = KnifeLevelParams.fromPhase(startPhase) {
    _state = engine.generator.generate(_params);
  }

  final KnifeEngine _engine;
  KnifeLevelParams _params;
  late KnifeState _state;
  double _rotationDeg = 0;
  int _direction = 1;
  int _msSinceFlip = 0;

  @override
  KnifeState get value => _state;

  KnifeLevelParams get params => _params;
  double get rotationDeg => _rotationDeg;

  /// Advance the rotation by [dtMs] milliseconds. Called by the screen's
  /// ticker (and by tests).
  void tickRotation(int dtMs) {
    if (_state.isOver) return;
    final dtSec = dtMs / 1000.0;
    _rotationDeg = _normalize(
      _rotationDeg + _params.spinSpeedDegPerSec * _direction * dtSec,
    );
    if (_params.flipsDirection) {
      _msSinceFlip += dtMs;
      if (_msSinceFlip >= _params.flipIntervalMs) {
        _direction = -_direction;
        _msSinceFlip = 0;
      }
    }
    notifyListeners();
  }

  /// Player taps "throw". Knife enters the target at the angle directly
  /// opposite the current rotation (top of the screen → 0° world →
  /// `-rotation` in target-local frame).
  ThrowOutcome throwKnife() {
    if (_state.isOver) return ThrowOutcome.ignored;
    final entryAngle = _normalize(-_rotationDeg);
    final next = _engine.rules.applyMove(_state, entryAngle);
    final outcome = next.isOver
        ? (next.isWon ? ThrowOutcome.phaseCleared : ThrowOutcome.collision)
        : ThrowOutcome.stuck;
    _state = next;
    notifyListeners();
    return outcome;
  }

  /// Move to the next phase, carrying the running score. Resets rotation.
  void advanceToNextPhase() {
    final next = _state.phase + 1;
    _params = KnifeLevelParams.fromPhase(next, carryScore: _state.score);
    _state = _engine.generator.generate(_params);
    _rotationDeg = 0;
    _direction = _params.spinDirection;
    _msSinceFlip = 0;
    notifyListeners();
  }

  /// Restart the run from phase 1 with score 0.
  void restartRun() {
    _params = KnifeLevelParams.fromPhase(1);
    _state = _engine.generator.generate(_params);
    _rotationDeg = 0;
    _direction = _params.spinDirection;
    _msSinceFlip = 0;
    notifyListeners();
  }

  static double _normalize(double a) {
    var v = a % 360;
    if (v < 0) v += 360;
    return v;
  }
}

enum ThrowOutcome { ignored, stuck, collision, phaseCleared }
