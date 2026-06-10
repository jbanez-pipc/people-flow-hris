import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'pf_spinner.dart';

/// Row with a bold section title and optional trailing text action,
/// ported from `SectionHeader`.
class PfSectionHeader extends StatelessWidget {
  const PfSectionHeader({
    super.key,
    required this.title,
    this.action,
    this.onAction,
    this.loading = false,
  });

  final String title;
  final String? action;
  final VoidCallback? onAction;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: AppText.style(size: 17, weight: FontWeight.w800, letterSpacingEm: -0.02),
              ),
              if (loading) ...[
                const SizedBox(width: 8),
                const PfSpinner(size: 14, strokeWidth: 2),
              ],
            ],
          ),
          if (action != null)
            GestureDetector(
              onTap: onAction,
              child: Text(
                action!,
                style: AppText.style(size: 14, weight: FontWeight.w700, color: AppColors.orange),
              ),
            ),
        ],
      ),
    );
  }
}
