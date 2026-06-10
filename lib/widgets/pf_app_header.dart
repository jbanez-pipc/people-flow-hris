import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'pf_icon.dart';

/// Screen top header with optional back button, title/subtitle and a
/// trailing action — ported from `AppHeader`.
class PfAppHeader extends StatelessWidget {
  const PfAppHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.trailing,
    this.large = false,
    this.transparent = false,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final Widget? trailing;
  final bool large;
  final bool transparent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: large
          ? const EdgeInsets.fromLTRB(20, 4, 20, 14)
          : const EdgeInsets.fromLTRB(16, 6, 16, 12),
      decoration: BoxDecoration(
        color: transparent ? Colors.transparent : AppColors.bg,
        border: transparent
            ? null
            : const Border(bottom: BorderSide(color: AppColors.line, width: 1)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (onBack != null) ...[
            GestureDetector(
              onTap: onBack,
              child: Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(color: AppColors.bg2, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: const PfIcon('chevronLeft', size: 22, weight: 2.2),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.style(
                    size: large ? 26 : 19,
                    weight: FontWeight.w800,
                    letterSpacingEm: -0.03,
                  ),
                ),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      subtitle!,
                      style: AppText.style(size: 13.5, weight: FontWeight.w500, color: AppColors.ink3),
                    ),
                  ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 10),
            trailing!,
          ],
        ],
      ),
    );
  }
}
