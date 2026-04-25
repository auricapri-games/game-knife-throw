import 'package:flutter/material.dart';

/// Auto-generated from auri-art-core palette: halloween.
///
/// All raw color literals must live in this file (DS layer). Game code
/// outside of `lib/ds/` references these tokens to keep the palette
/// in lock-step with the rest of the factory.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFFFF6B1A);
  static const Color secondary = Color(0xFF7209B7);
  static const Color background = Color(0xFF1A0A1F);
  static const Color backgroundAlt = Color(0xFF2D1B3D);
  static const Color text = Color(0xFFFFE6A7);
  static const Color accent = Color(0xFF39FF14);

  // Surfaces / overlays — derived once here so screens never recreate
  // raw Color() instances.
  static const Color cardSurface = Color(0xCC2D1B3D);
  static const Color cardSurfaceLight = Color(0x1AFFFFFF);
  static const Color outline = Color(0x33FFE6A7);
  static const Color shadow = Color(0x80000000);
  static const Color overlay = Color(0xCC1A0A1F);
  static const Color transparent = Color(0x00000000);
  static const Color highlight = Color(0x1AFF6B1A);
  static const Color danger = Color(0xFFE63946);
  static const Color success = Color(0xFF39FF14);
}
