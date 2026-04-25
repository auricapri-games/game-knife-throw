import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';

import '../ds/app_colors.dart';
import '../l10n/game_strings.dart';
import '../widgets/game_card.dart';
import '../widgets/gradient_background.dart';
import 'gameplay_screen.dart';
import 'home_screen.dart';

class GameOverScreen extends StatelessWidget {
  const GameOverScreen({
    super.key,
    required this.score,
    required this.phase,
  });

  final int score;
  final int phase;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (ctx, c) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: c.maxHeight),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 24,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          const _Skull(),
                          const Text(
                            GameStrings.labelGameOver,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.danger,
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.6,
                            ),
                          ),
                          GameCard(
                            child: Column(
                              children: [
                                const Text(
                                  GameStrings.labelPhase,
                                  style: TextStyle(color: AppColors.text),
                                ),
                                Text(
                                  phase.toString(),
                                  style: const TextStyle(
                                    color: AppColors.text,
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  GameStrings.labelTotalScore,
                                  style: TextStyle(color: AppColors.text),
                                ),
                                Text(
                                  score.toString(),
                                  style: const TextStyle(
                                    color: AppColors.accent,
                                    fontSize: 36,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PrimaryButton(
                            label: GameStrings.btnTryAgain,
                            icon: Icons.refresh,
                            onPressed: () {
                              Navigator.of(context).pushReplacement<void, void>(
                                MaterialPageRoute<void>(
                                  builder: (_) => const GameplayScreen(),
                                ),
                              );
                            },
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute<void>(
                                  builder: (_) => const HomeScreen(),
                                ),
                                (_) => false,
                              );
                            },
                            child: const Text(
                              GameStrings.btnHome,
                              style: TextStyle(color: AppColors.text),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Skull extends StatelessWidget {
  const _Skull();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 600),
      tween: Tween<double>(begin: 0, end: 1),
      curve: Curves.easeOutBack,
      builder: (_, t, child) => Transform.scale(scale: t, child: child),
      child: const Icon(
        Icons.dangerous_rounded,
        color: AppColors.danger,
        size: 96,
      ),
    );
  }
}
