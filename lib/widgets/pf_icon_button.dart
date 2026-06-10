import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'pf_icon.dart';

/// Circular icon button with an optional unread-dot badge, ported from `IconButton`.
class PfIconButton extends StatelessWidget {
  const PfIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.badge = false,
    this.background = AppColors.bg2,
    this.color = AppColors.ink,
  });

  final String icon;
  final VoidCallback? onPressed;
  final bool badge;
  final Color background;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: SizedBox(
        width: 40,
        height: 40,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: background, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: PfIcon(icon, size: 21, weight: 2, color: color),
            ),
            if (badge)
              Positioned(
                top: 6,
                right: 7,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.orange,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
