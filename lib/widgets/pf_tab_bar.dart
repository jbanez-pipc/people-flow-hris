import 'dart:ui';

import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'pf_icon.dart';

class PfTabItem {
  const PfTabItem(this.id, this.label, this.icon, {this.center = false});

  final String id;
  final String label;
  final String icon;
  final bool center;
}

/// The 5 bottom-navigation destinations, ported from `TABS`.
const pfTabs = [
  PfTabItem('home', 'Home', 'house'),
  PfTabItem('leave', 'Leave', 'calendar'),
  PfTabItem('clock', 'Clock', 'fingerprint', center: true),
  PfTabItem('file201', '201 File', 'folder'),
  PfTabItem('profile', 'Profile', 'user'),
];

/// Bottom tab bar with a raised, gradient center action — ported from `TabBar`.
class PfTabBar extends StatelessWidget {
  const PfTabBar({super.key, required this.active, required this.onChanged});

  final String active;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 10, 8, 4),
          decoration: const BoxDecoration(
            color: Color(0xEBFFFFFF),
            border: Border(top: BorderSide(color: AppColors.line, width: 1)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: pfTabs.map((t) {
              final on = active == t.id;
              if (t.center) {
                return Expanded(
                  child: GestureDetector(
                    onTap: () => onChanged(t.id),
                    behavior: HitTestBehavior.opaque,
                    child: Transform.translate(
                      offset: const Offset(0, -22),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedScale(
                            scale: on ? 1.04 : 1,
                            duration: const Duration(milliseconds: 160),
                            curve: Curves.easeOut,
                            child: Container(
                              width: 58,
                              height: 58,
                              decoration: BoxDecoration(
                                gradient: AppColors.orangeGradient,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 4),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.orange.withValues(alpha: on ? 0.5 : 0.38),
                                    blurRadius: on ? 24 : 18,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: PfIcon(t.icon, size: 27, weight: 2.1, color: Colors.white),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            t.label,
                            style: AppText.style(
                              size: 10.5,
                              weight: FontWeight.w700,
                              color: on ? AppColors.orange : AppColors.ink4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }
              return Expanded(
                child: GestureDetector(
                  onTap: () => onChanged(t.id),
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PfIcon(
                          t.icon,
                          size: 25,
                          weight: on ? 2.4 : 1.9,
                          color: on ? AppColors.orange : AppColors.ink4,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          t.label,
                          style: AppText.style(
                            size: 10.5,
                            weight: on ? FontWeight.w700 : FontWeight.w600,
                            color: on ? AppColors.orange : AppColors.ink4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
