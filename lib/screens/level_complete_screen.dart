import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';

import '../ds/app_colors.dart';
import '../l10n/game_strings.dart';
import '../widgets/game_card.dart';
import '../widgets/gradient_background.dart';
import 'gameplay_screen.dart';
import 'home_screen.dart';

class LevelCompleteScreen extends StatelessWidget {
  const LevelCompleteScreen({
    super.key,
    required this.phase,
    required this.score,
  });

  final int phase;
  final int score;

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
                          const _Trophy(),
                          const Text(
                            GameStrings.labelLevelComplete,
                            style: TextStyle(
                              color: AppColors.accent,
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2,
                            ),
                          ),
                          GameCard(
                            child: Column(
                              children: [
                                const Text(
                                  GameStrings.labelPhase,
                                  style: TextStyle(
                                    color: AppColors.text,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  phase.toString(),
                                  style: const TextStyle(
                                    color: AppColors.accent,
                                    fontSize: 36,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  GameStrings.labelTotalScore,
                                  style: TextStyle(
                                    color: AppColors.text,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  score.toString(),
                                  style: const TextStyle(
                                    color: AppColors.text,
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PrimaryButton(
                            label: GameStrings.btnNextPhase,
                            icon: Icons.skip_next,
                            onPressed: () {
                              Navigator.of(context).pushReplacement<void, void>(
                                MaterialPageRoute<void>(
                                  builder: (_) => GameplayScreen(
                                    startPhase: phase + 1,
                                  ),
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
                              style: TextStyle(
                                color: AppColors.text,
                                letterSpacing: 1,
                              ),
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

class _Trophy extends StatelessWidget {
  const _Trophy();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 700),
      tween: Tween<double>(begin: 0, end: 1),
      curve: Curves.elasticOut,
      builder: (_, t, child) => Transform.scale(scale: t, child: child),
      child: const Icon(
        Icons.emoji_events,
        color: AppColors.accent,
        size: 96,
      ),
    );
  }
}
