import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_text.dart';
import 'pf_icon.dart';

/// Small pill-shaped status label, ported from `Badge` + `BADGE_COLORS`.
///
/// [color] is one of the design's badge color keys: green, blue, yellow,
/// red, orange, grey.
class PfBadge extends StatelessWidget {
  const PfBadge({
    super.key,
    required this.label,
    this.color = 'grey',
    this.dot = false,
    this.icon,
  });

  final String label;
  final String color;
  final bool dot;
  final String? icon;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = AppColors.badge(color);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.pill)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(width: 6, height: 6, decoration: BoxDecoration(color: fg, shape: BoxShape.circle)),
            const SizedBox(width: 5),
          ],
          if (icon != null) ...[
            PfIcon(icon!, size: 13, weight: 2.4, color: fg),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: AppText.style(size: 11.5, weight: FontWeight.w700, letterSpacingEm: 0.01, color: fg),
          ),
        ],
      ),
    );
  }
}
