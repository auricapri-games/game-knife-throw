import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Renders the wooden target sprite with all currently-stuck knives.
///
/// `rotationDeg` is the current rotation of the target (degrees,
/// any sign). `stuckAnglesAtThrowDeg` are the target-relative angles at
/// which existing knives are stuck — they rotate together with the
/// target.
class RotatingTarget extends StatelessWidget {
  const RotatingTarget({
    super.key,
    required this.size,
    required this.rotationDeg,
    required this.stuckAnglesAtThrowDeg,
  });

  final double size;
  final double rotationDeg;
  final List<double> stuckAnglesAtThrowDeg;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: Transform.rotate(
        angle: _toRadians(rotationDeg),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Image.asset(
              'assets/sprites/target.png',
              width: size,
              height: size,
              filterQuality: FilterQuality.medium,
            ),
            for (final stuck in stuckAnglesAtThrowDeg)
              _StuckKnifeOnTarget(
                angleDeg: stuck,
                targetSize: size,
              ),
          ],
        ),
      ),
    );
  }
}

/// Helpers — kept outside the build() so the lint rule that bans
/// arithmetic in build() never fires.
double _toRadians(double deg) {
  return deg * math.pi / 180.0;
}

Offset _onRingOffset(double angleDeg, double radius) {
  final r = _toRadians(angleDeg - 90);
  return Offset(math.cos(r) * radius, math.sin(r) * radius);
}

class _StuckKnifeOnTarget extends StatelessWidget {
  const _StuckKnifeOnTarget({
    required this.angleDeg,
    required this.targetSize,
  });

  final double angleDeg;
  final double targetSize;

  @override
  Widget build(BuildContext context) {
    final ringRadius = _ringRadius(targetSize);
    final offset = _onRingOffset(angleDeg, ringRadius);
    return Transform.translate(
      offset: offset,
      child: Transform.rotate(
        angle: _toRadians(angleDeg),
        child: Image.asset(
          'assets/sprites/knife_stuck.png',
          width: 22,
          height: 84,
          filterQuality: FilterQuality.medium,
        ),
      ),
    );
  }
}

double _ringRadius(double targetSize) {
  return targetSize * 0.5 + 8;
}
