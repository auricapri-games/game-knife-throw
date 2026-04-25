import 'package:flutter/material.dart';

import '../ds/app_colors.dart';
import '../l10n/game_strings.dart';

/// Top-of-screen score indicator (used during gameplay + on home).
class ScorePill extends StatelessWidget {
  const ScorePill({
    super.key,
    required this.score,
    required this.phase,
    required this.knivesRemaining,
  });

  final int score;
  final int phase;
  final int knivesRemaining;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.outline, width: 1),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Cell(label: GameStrings.labelPhase, value: phase.toString()),
          const _Sep(),
          _Cell(label: GameStrings.labelScore, value: score.toString()),
          const _Sep(),
          _Cell(
            label: GameStrings.labelKnives,
            value: knivesRemaining.toString(),
          ),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.text,
            fontSize: 9,
            letterSpacing: 1.4,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.accent,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _Sep extends StatelessWidget {
  const _Sep();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      width: 1,
      height: 26,
      color: AppColors.outline,
    );
  }
}
