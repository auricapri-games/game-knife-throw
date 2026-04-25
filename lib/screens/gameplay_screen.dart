import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ds/app_colors.dart';
import '../l10n/game_strings.dart';
import '../widgets/flying_knife.dart';
import '../widgets/gradient_background.dart';
import '../widgets/knife_controller.dart';
import '../widgets/knives_remaining_strip.dart';
import '../widgets/rotating_target.dart';
import '../widgets/score_pill.dart';
import 'game_over_screen.dart';
import 'level_complete_screen.dart';

const String _kBestKey = 'knife_throw_best';
const Duration _flyDuration = Duration(milliseconds: 220);

/// The actual playable scene — rotating target + tap-to-throw + ticker.
class GameplayScreen extends StatefulWidget {
  const GameplayScreen({super.key, this.startPhase = 1});

  final int startPhase;

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen>
    with TickerProviderStateMixin {
  late final KnifeController _controller;
  late final Ticker _ticker;
  late final AnimationController _flightCtl;
  late final AnimationController _hitFlash;
  Duration _lastTick = Duration.zero;
  bool _hasInteracted = false;
  bool _navigating = false;

  @override
  void initState() {
    super.initState();
    _controller = KnifeController(startPhase: widget.startPhase);
    _flightCtl = AnimationController(vsync: this, duration: _flyDuration);
    _hitFlash = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    final dt = elapsed - _lastTick;
    _lastTick = elapsed;
    final ms = dt.inMilliseconds;
    if (ms > 0 && ms < 100) {
      _controller.tickRotation(ms);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _flightCtl.dispose();
    _hitFlash.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onTap() async {
    if (_navigating) return;
    if (_flightCtl.isAnimating) return;
    if (_controller.value.isOver) return;

    if (!_hasInteracted) {
      _hasInteracted = true;
    }

    unawaited(HapticFeedback.lightImpact());
    await _flightCtl.forward(from: 0);

    final outcome = _controller.throwKnife();
    _flightCtl.value = 0;

    switch (outcome) {
      case ThrowOutcome.stuck:
        unawaited(HapticFeedback.selectionClick());
      case ThrowOutcome.collision:
        unawaited(_hitFlash.forward(from: 0));
        await Future<void>.delayed(const Duration(milliseconds: 600));
        await _saveBestAndNavigateGameOver();
      case ThrowOutcome.phaseCleared:
        await Future<void>.delayed(const Duration(milliseconds: 500));
        await _navigateLevelComplete();
      case ThrowOutcome.ignored:
        break;
    }
  }

  Future<void> _saveBestAndNavigateGameOver() async {
    if (_navigating || !mounted) return;
    _navigating = true;
    final prefs = await SharedPreferences.getInstance();
    final prev = prefs.getInt(_kBestKey) ?? 0;
    final score = _controller.value.score;
    if (score > prev) {
      await prefs.setInt(_kBestKey, score);
    }
    if (!mounted) return;
    await Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute<void>(
        builder: (_) => GameOverScreen(
          score: score,
          phase: _controller.value.phase,
        ),
      ),
    );
  }

  Future<void> _navigateLevelComplete() async {
    if (_navigating || !mounted) return;
    _navigating = true;
    final state = _controller.value;
    await Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute<void>(
        builder: (_) => LevelCompleteScreen(
          phase: state.phase,
          score: state.score,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _onTap,
            child: AnimatedBuilder(
              animation: Listenable.merge([_controller, _flightCtl, _hitFlash]),
              builder: (_, __) => _GameplayLayout(
                rotationDeg: _controller.rotationDeg,
                state: _controller.value,
                totalKnives:
                    _controller.params.knivesRequired,
                flightProgress: _flightCtl.value,
                hitFlash: _hitFlash.value,
                hasInteracted: _hasInteracted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pure layout — no logic, no math beyond positioning constants.
class _GameplayLayout extends StatelessWidget {
  const _GameplayLayout({
    required this.rotationDeg,
    required this.state,
    required this.totalKnives,
    required this.flightProgress,
    required this.hitFlash,
    required this.hasInteracted,
  });

  final double rotationDeg;
  final dynamic state;
  final int totalKnives;
  final double flightProgress;
  final double hitFlash;
  final bool hasInteracted;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        children: [
          ScorePill(
            score: state.score as int,
            phase: state.phase as int,
            knivesRemaining: state.knivesRemaining as int,
          ),
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                _TargetArea(
                  rotationDeg: rotationDeg,
                  stuckAngles: state.stuckAngles as List<double>,
                ),
                _HitFlashOverlay(progress: hitFlash),
                _ThrownKnifeFlight(progress: flightProgress),
                if (!hasInteracted) const _TutorialHint(),
              ],
            ),
          ),
          KnivesStripBackdrop(
            child: KnivesRemainingStrip(
              total: totalKnives,
              remaining: state.knivesRemaining as int,
            ),
          ),
        ],
      ),
    );
  }
}

class _TargetArea extends StatelessWidget {
  const _TargetArea({
    required this.rotationDeg,
    required this.stuckAngles,
  });

  final double rotationDeg;
  final List<double> stuckAngles;

  @override
  Widget build(BuildContext context) {
    return RotatingTarget(
      size: 240,
      rotationDeg: rotationDeg,
      stuckAnglesAtThrowDeg: stuckAngles,
    );
  }
}

class _ThrownKnifeFlight extends StatelessWidget {
  const _ThrownKnifeFlight({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment(0, _flightAlignmentY(progress)),
      child: Opacity(
        opacity: _flightOpacity(progress),
        child: const FlyingKnife(height: 90, width: 24),
      ),
    );
  }
}

double _flightAlignmentY(double progress) {
  // 0 → 0.95 (bottom), 1 → -0.05 (just above center)
  return 0.95 - progress * 1.0;
}

double _flightOpacity(double progress) {
  // Visible while flying; hides once it sticks.
  if (progress <= 0) return 0;
  if (progress >= 0.95) return 0;
  return 1;
}

class _HitFlashOverlay extends StatelessWidget {
  const _HitFlashOverlay({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 80),
        opacity: progress,
        child: const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              colors: [
                AppColors.danger,
                AppColors.transparent,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TutorialHint extends StatelessWidget {
  const _TutorialHint();

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 16,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.outline, width: 1),
        ),
        child: const Text(
          GameStrings.tutorialHint,
          style: TextStyle(
            color: AppColors.text,
            fontSize: 13,
            letterSpacing: 0.8,
          ),
        ),
      ),
    );
  }
}
