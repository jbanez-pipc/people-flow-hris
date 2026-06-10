import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../pf_button.dart';
import '../pf_icon.dart';

/// Centered "nothing here" placeholder with icon, title, subtitle and an
/// optional CTA button — ported from `EmptyState`.
class PfEmptyState extends StatelessWidget {
  const PfEmptyState({
    super.key,
    this.icon = 'inbox',
    required this.title,
    required this.subtitle,
    this.cta,
    this.onCta,
  });

  final String icon;
  final String title;
  final String subtitle;
  final String? cta;
  final VoidCallback? onCta;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 56),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                color: AppColors.orangeSoft,
                borderRadius: BorderRadius.circular(28),
              ),
              alignment: Alignment.center,
              child: const PfIcon('inbox', size: 42, weight: 1.6, color: AppColors.orange),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppText.style(size: 19, weight: FontWeight.w800, letterSpacingEm: -0.02),
            ),
            const SizedBox(height: 7),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 250),
              child: Text(
                subtitle,
                textAlign: TextAlign.center,
                style: AppText.style(size: 14.5, weight: FontWeight.w500, color: AppColors.ink3, height: 1.5),
              ),
            ),
            if (cta != null) ...[
              const SizedBox(height: 22),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 220),
                child: PfButton(label: cta!, size: PfButtonSize.md, icon: 'plus', onPressed: onCta),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
