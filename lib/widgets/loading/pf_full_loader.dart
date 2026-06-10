import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../logo.dart';
import '../pf_spinner.dart';

/// Full-screen loading overlay (logo + spinner + label), ported from `FullLoader`.
///
/// Place inside a [Stack] (e.g. as the last child) — it fills its parent.
class PfFullLoader extends StatelessWidget {
  const PfFullLoader({super.key, this.label = 'Loading…'});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: AppColors.bg,
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Logo(size: 62),
            const SizedBox(height: 22),
            const PfSpinner(size: 30, strokeWidth: 3),
            const SizedBox(height: 22),
            Text(label, style: AppText.style(size: 14, weight: FontWeight.w600, color: AppColors.ink3)),
          ],
        ),
      ),
    );
  }
}
