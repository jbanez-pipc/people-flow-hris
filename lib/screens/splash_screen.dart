import 'dart:math' show pi;

import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/app_text.dart';
import '../widgets/logo.dart';
import '../widgets/pf_button.dart';
import '../widgets/pf_icon.dart';

/// Welcome / onboarding screen with floating feature pills and a "Get
/// Started" CTA, ported from `SplashScreen`.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key, required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final h = constraints.maxHeight;
              return Stack(
                children: [
                  Positioned(
                    top: h * 0.12,
                    left: -w * 0.18,
                    child: const _Blob(size: 260, color: Color(0x2EFF5A1F)),
                  ),
                  Positioned(
                    bottom: h * 0.06,
                    right: -w * 0.22,
                    child: const _Blob(size: 300, color: Color(0x1F0057FF)),
                  ),
                  Positioned(
                    top: h * 0.11,
                    left: 28,
                    child: Transform.rotate(
                      angle: -5 * pi / 180,
                      child: const _FloatChip(icon: 'fingerprint', color: 'orange', text: 'Clock in'),
                    ),
                  ),
                  Positioned(
                    top: h * 0.20,
                    right: 26,
                    child: Transform.rotate(
                      angle: 5 * pi / 180,
                      child: const _FloatChip(icon: 'calendar', color: 'blue', text: 'File leave'),
                    ),
                  ),
                  Positioned(
                    top: h * 0.30,
                    left: 36,
                    child: Transform.rotate(
                      angle: -4 * pi / 180,
                      child: const _FloatChip(icon: 'receipt', color: 'green', text: 'Payslip'),
                    ),
                  ),
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Logo(size: 84),
                          const SizedBox(height: 26),
                          RichText(
                            text: TextSpan(
                              style: AppText.style(size: 36, weight: FontWeight.w800, letterSpacingEm: -0.03),
                              children: [
                                const TextSpan(text: 'People'),
                                TextSpan(
                                  text: 'Flow',
                                  style: AppText.style(
                                    size: 36,
                                    weight: FontWeight.w800,
                                    letterSpacingEm: -0.03,
                                    color: AppColors.orange,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 280),
                            child: Text(
                              'Your whole work life — attendance, leaves, payslips and your 201 file — in one place.',
                              textAlign: TextAlign.center,
                              style: AppText.style(size: 16.5, weight: FontWeight.w500, color: AppColors.ink3, height: 1.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            children: [
              PfButton(label: 'Get Started', icon: 'arrowRight', onPressed: onStart),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: onStart,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    'I already have an account',
                    style: AppText.style(size: 14.5, weight: FontWeight.w600, color: AppColors.ink3),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)], stops: const [0, 0.7]),
        ),
      ),
    );
  }
}

class _FloatChip extends StatelessWidget {
  const _FloatChip({required this.icon, required this.color, required this.text});

  final String icon;
  final String color;
  final String text;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = AppColors.badge(color);
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 9, 14, 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: PfIcon(icon, size: 17, weight: 2.2, color: fg),
          ),
          const SizedBox(width: 8),
          Text(text, style: AppText.style(size: 13.5, weight: FontWeight.w700)),
        ],
      ),
    );
  }
}
