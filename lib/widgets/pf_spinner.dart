import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Small circular loading spinner, ported from `.pf-spinner` / `.pf-spinner.sm`.
class PfSpinner extends StatelessWidget {
  const PfSpinner({super.key, this.size = 18, this.color = AppColors.orange, this.strokeWidth = 2.2});

  final double size;
  final Color color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(strokeWidth: strokeWidth, color: color),
    );
  }
}
