import 'package:flutter/material.dart';

import '../ds/app_colors.dart';

/// Fullscreen halloween-themed background with a soft radial vignette
/// over a top→bottom gradient. Used as the base layer of every screen.
class GradientBackground extends StatelessWidget {
  const GradientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.backgroundAlt,
            AppColors.background,
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const _Vignette(),
          child,
        ],
      ),
    );
  }
}

class _Vignette extends StatelessWidget {
  const _Vignette();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          radius: 1.2,
          colors: [
            AppColors.transparent,
            AppColors.shadow,
          ],
          stops: [0.4, 1.0],
        ),
      ),
    );
  }
}
