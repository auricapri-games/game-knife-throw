import 'package:flutter/material.dart';

import '../ds/app_colors.dart';
import 'flying_knife.dart';

/// Bottom-of-screen row showing one mini-knife per knife the player still
/// has to throw this phase. Already-thrown ones fade out.
class KnivesRemainingStrip extends StatelessWidget {
  const KnivesRemainingStrip({
    super.key,
    required this.total,
    required this.remaining,
  });

  final int total;
  final int remaining;

  @override
  Widget build(BuildContext context) {
    final indices = List<int>.generate(total, (i) => i);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final i in indices)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 250),
              opacity: _opacityFor(i, total, remaining),
              child: const FlyingKnife(height: 32, width: 9),
            ),
          ),
      ],
    );
  }
}

double _opacityFor(int index, int total, int remaining) {
  // Knives are consumed left → right.
  final consumed = total - remaining;
  if (index < consumed) return 0.18;
  return 1.0;
}

/// Lightweight glow that sits behind the strip (decorative).
class KnivesStripBackdrop extends StatelessWidget {
  const KnivesStripBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.outline, width: 1),
      ),
      child: child,
    );
  }
}
