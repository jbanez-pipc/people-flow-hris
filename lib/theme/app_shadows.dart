import 'package:flutter/material.dart';

/// Box-shadow tokens ported from `--pf-shadow-*` CSS variables.
class AppShadows {
  AppShadows._();

  static const List<BoxShadow> sm = [
    BoxShadow(color: Color(0x0A000000), blurRadius: 2, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x0F000000), blurRadius: 3, offset: Offset(0, 1)),
  ];

  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x0F000000), blurRadius: 8, offset: Offset(0, 2)),
    BoxShadow(color: Color(0x0D000000), blurRadius: 20, offset: Offset(0, 6)),
  ];

  static const List<BoxShadow> lg = [
    BoxShadow(color: Color(0x1F000000), blurRadius: 28, offset: Offset(0, 8)),
  ];

  static const List<BoxShadow> orange = [
    BoxShadow(color: Color(0x4DFF5A1F), blurRadius: 20, offset: Offset(0, 8)),
  ];
}
