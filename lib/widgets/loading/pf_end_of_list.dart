import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../pf_button.dart';
import '../pf_icon.dart';

/// Divider with centered "— text —" caption, ported from `EndOfList`.
class PfEndOfList extends StatelessWidget {
  const PfEndOfList({super.key, this.text = 'No more records'});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 20, 8, 4),
      child: Row(
        children: [
          Expanded(child: Container(height: 1, color: AppColors.line)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              '— $text —',
              style: AppText.style(size: 12, weight: FontWeight.w600, color: AppColors.ink4),
            ),
          ),
          Expanded(child: Container(height: 1, color: AppColors.line)),
        ],
      ),
    );
  }
}

/// "Load More" button or "all caught up" message, ported from `LoadMoreBtn`.
class PfLoadMoreBtn extends StatelessWidget {
  const PfLoadMoreBtn({super.key, this.loading = false, this.done = false, this.onPressed});

  final bool loading;
  final bool done;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    if (done) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(0, 18, 0, 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "You're all caught up",
              style: AppText.style(size: 13.5, weight: FontWeight.w600, color: AppColors.ink4),
            ),
            const SizedBox(width: 6),
            const PfIcon('check', size: 14, weight: 3, color: AppColors.ink4),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 16, 0, 4),
      child: PfButton(
        label: 'Load More',
        variant: PfButtonVariant.outline,
        size: PfButtonSize.md,
        loading: loading,
        onPressed: onPressed,
      ),
    );
  }
}
