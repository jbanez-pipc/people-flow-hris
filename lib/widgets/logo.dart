import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// PeopleFlow brand mark — a shield/leaf silhouette with a "person" face,
/// ported from the design's inline SVG path.
class Logo extends StatelessWidget {
  const Logo({super.key, this.size = 28, this.color = AppColors.orange});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _LogoPainter(color)),
    );
  }
}

class _LogoPainter extends CustomPainter {
  _LogoPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 32;

    final shield = Path()
      ..moveTo(16 * s, 2.5 * s)
      ..cubicTo(19.6 * s, 4.9 * s, 23 * s, 5.9 * s, 27 * s, 5.9 * s)
      ..cubicTo(27 * s, 15.7 * s, 22.8 * s, 23.3 * s, 16 * s, 27.5 * s)
      ..cubicTo(9.2 * s, 23.3 * s, 5 * s, 15.7 * s, 5 * s, 5.9 * s)
      ..cubicTo(9 * s, 5.9 * s, 12.4 * s, 4.9 * s, 16 * s, 2.5 * s)
      ..close();
    canvas.drawPath(shield, Paint()..color = color);

    canvas.drawCircle(Offset(16 * s, 13 * s), 3.1 * s, Paint()..color = Colors.white);

    final smile = Path()
      ..moveTo(11 * s, 22 * s)
      ..cubicTo(11 * s, 19.2 * s, 13.2 * s, 17.4 * s, 16 * s, 17.4 * s)
      ..cubicTo(18.8 * s, 17.4 * s, 21 * s, 19.2 * s, 21 * s, 22 * s);
    canvas.drawPath(
      smile,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.1 * s
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _LogoPainter oldDelegate) => oldDelegate.color != color;
}

/// "PeopleFlow" wordmark — [Logo] + brand name, with "Flow" highlighted in orange.
class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.size = 20, this.light = false});

  final double size;
  final bool light;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Logo(size: size * 1.35),
        const SizedBox(width: 8),
        RichText(
          text: TextSpan(
            style: AppText.style(
              size: size,
              weight: FontWeight.w800,
              letterSpacingEm: -0.02,
              color: light ? Colors.white : AppColors.ink,
            ),
            children: [
              const TextSpan(text: 'People'),
              TextSpan(
                text: 'Flow',
                style: AppText.style(
                  size: size,
                  weight: FontWeight.w800,
                  letterSpacingEm: -0.02,
                  color: AppColors.orange,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
