import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Typography helper ported from the design's "Plus Jakarta Sans" font stack.
///
/// The design expresses letter-spacing in `em` (relative to font size), so
/// [style] takes [letterSpacingEm] and converts it to Flutter's absolute
/// logical-pixel `letterSpacing`.
class AppText {
  AppText._();

  static TextStyle style({
    double size = 15,
    FontWeight weight = FontWeight.w500,
    Color color = AppColors.ink,
    double letterSpacingEm = 0,
    double? height,
    TextDecoration? decoration,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacingEm * size,
      height: height,
      decoration: decoration,
    );
  }
}
