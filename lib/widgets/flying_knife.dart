import 'package:flutter/material.dart';

/// A single knife sprite that animates from start (bottom of screen) to
/// stick position (just below the rotating target). Reusable for the
/// "next knife to throw" indicator and the in-flight knife.
class FlyingKnife extends StatelessWidget {
  const FlyingKnife({
    super.key,
    this.height = 84,
    this.width = 22,
  });

  final double height;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/sprites/knife.png',
      width: width,
      height: height,
      filterQuality: FilterQuality.medium,
    );
  }
}
