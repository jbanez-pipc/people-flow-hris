import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_shadows.dart';

/// Shimmering placeholder block, ported from `Skel` / `.pf-skel`.
class PfSkel extends StatefulWidget {
  const PfSkel({
    super.key,
    this.width,
    this.height = 14,
    this.radius = 7,
    this.circle = false,
  });

  /// Null means "fill available width" (`width: '100%'` in the design).
  final double? width;
  final double height;
  final double radius;
  final bool circle;

  @override
  State<PfSkel> createState() => _PfSkelState();
}

class _PfSkelState extends State<PfSkel> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        return Container(
          width: widget.width ?? double.infinity,
          height: widget.height,
          decoration: BoxDecoration(
            shape: widget.circle ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: widget.circle ? null : BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment(-1 + 2 * t, 0),
              end: Alignment(1 + 2 * t, 0),
              colors: const [AppColors.skel, AppColors.skelHi, AppColors.skel],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
        );
      },
    );
  }
}

/// Card-shaped skeleton row (avatar + two text lines + pill), ported from `CardSkeleton`.
class PfCardSkeleton extends StatelessWidget {
  const PfCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const PfSkel(width: 46, height: 46, circle: true),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FractionallySizedBox(widthFactor: 0.62, child: const PfSkel(height: 13)),
                const SizedBox(height: 9),
                FractionallySizedBox(widthFactor: 0.42, child: const PfSkel(height: 11)),
              ],
            ),
          ),
          const SizedBox(width: 13),
          const PfSkel(width: 62, height: 24, radius: AppRadius.pill),
        ],
      ),
    );
  }
}

/// Column of [PfCardSkeleton]s, ported from `ListSkeleton`.
class PfListSkeleton extends StatelessWidget {
  const PfListSkeleton({super.key, this.count = 5, this.gap = 12});

  final int count;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) SizedBox(height: gap),
          const PfCardSkeleton(),
        ],
      ],
    );
  }
}

/// Bottom "loading more" rows for infinite scroll, ported from `LoadingRows`.
class PfLoadingRows extends StatelessWidget {
  const PfLoadingRows({super.key, this.count = 3});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: PfListSkeleton(count: count),
    );
  }
}
