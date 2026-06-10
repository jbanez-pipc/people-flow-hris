import 'package:flutter/material.dart';

/// Color tokens ported from the PeopleFlow design's `:root` CSS variables.
class AppColors {
  AppColors._();

  // Orange (primary / brand)
  static const orange = Color(0xFFFF5A1F);
  static const orangeLight = Color(0xFFFF7A47);
  static const orange600 = Color(0xFFE84E16);
  static const orange700 = Color(0xFFC8420F);
  static const orangeSoft = Color(0xFFFFF1EB);
  static const orangeTint = Color(0xFFFFE3D5);

  static const orangeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [orangeLight, orange],
  );

  // Blue (secondary)
  static const blue = Color(0xFF0057FF);
  static const blue600 = Color(0xFF0047D1);
  static const blueSoft = Color(0xFFEAF0FF);

  // Ink (text)
  static const ink = Color(0xFF222222);
  static const ink2 = Color(0xFF4A4A4A);
  static const ink3 = Color(0xFF717171);
  static const ink4 = Color(0xFF9A9A9A);

  // Backgrounds / lines
  static const bg = Color(0xFFFFFFFF);
  static const bg2 = Color(0xFFF7F7F7);
  static const line = Color(0xFFEBEBEB);
  static const line2 = Color(0xFFDDDDDD);

  // Skeleton shimmer
  static const skel = Color(0xFFECECEC);
  static const skelHi = Color(0xFFF7F7F7);

  // Status / badge colors
  static const green = Color(0xFF1B9E5A);
  static const greenSoft = Color(0xFFE5F5EC);
  static const yellow = Color(0xFFE0A100);
  static const yellowSoft = Color(0xFFFCF3DA);
  static const red = Color(0xFFE03131);
  static const redSoft = Color(0xFFFCEAEA);
  static const greyBadge = Color(0xFF717171);
  static const greySoft = Color(0xFFF0F0F0);

  /// Maps a `BADGE_COLORS` key from the design (green/blue/yellow/red/orange/grey)
  /// to its {background, foreground} pair.
  static (Color bg, Color fg) badge(String key) {
    switch (key) {
      case 'green':
        return (greenSoft, green);
      case 'blue':
        return (blueSoft, blue);
      case 'yellow':
        return (yellowSoft, yellow);
      case 'red':
        return (redSoft, red);
      case 'orange':
        return (orangeSoft, orange);
      case 'grey':
      default:
        return (greySoft, greyBadge);
    }
  }
}
