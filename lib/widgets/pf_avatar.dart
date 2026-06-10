import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_shadows.dart';

/// Circular avatar showing initials over the brand gradient, ported from `Avatar`.
class PfAvatar extends StatelessWidget {
  const PfAvatar({super.key, this.name = 'Belle Santos', this.size = 44, this.ring = false});

  final String name;
  final double size;
  final bool ring;

  String get _initials {
    final words = name.trim().split(RegExp(r'\s+'));
    return words.take(2).map((w) => w.isEmpty ? '' : w[0]).join().toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.orangeGradient,
        shape: BoxShape.circle,
        border: ring ? Border.all(color: Colors.white, width: 2.5) : null,
        boxShadow: ring ? AppShadows.sm : null,
      ),
      alignment: Alignment.center,
      child: Text(
        _initials,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.38,
        ),
      ),
    );
  }
}
