import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_text.dart';
import 'pf_icon.dart';
import 'pf_spinner.dart';

enum PfButtonVariant { primary, secondary, outline, ghost, dark }

enum PfButtonSize { lg, md, sm }

class _SizeSpec {
  const _SizeSpec(this.height, this.fontSize, this.hPadding);
  final double height;
  final double fontSize;
  final double hPadding;
}

class _VariantSpec {
  const _VariantSpec({
    required this.bg,
    required this.fg,
    this.border,
    this.shadow,
  });
  final Color bg;
  final Color fg;
  final Border? border;
  final List<BoxShadow>? shadow;
}

const _sizes = {
  PfButtonSize.lg: _SizeSpec(56, 17, 24),
  PfButtonSize.md: _SizeSpec(48, 15.5, 20),
  PfButtonSize.sm: _SizeSpec(38, 14, 16),
};

final _variants = {
  PfButtonVariant.primary: _VariantSpec(
    bg: AppColors.orange,
    fg: Colors.white,
    shadow: const [BoxShadow(color: Color(0x4DFF5A1F), blurRadius: 20, offset: Offset(0, 8))],
  ),
  PfButtonVariant.secondary: _VariantSpec(
    bg: AppColors.blue,
    fg: Colors.white,
    shadow: const [BoxShadow(color: Color(0x470057FF), blurRadius: 18, offset: Offset(0, 8))],
  ),
  PfButtonVariant.outline: _VariantSpec(
    bg: Colors.transparent,
    fg: AppColors.orange,
    border: Border.all(color: AppColors.orange, width: 1.6),
  ),
  PfButtonVariant.ghost: const _VariantSpec(bg: AppColors.bg2, fg: AppColors.ink),
  PfButtonVariant.dark: _VariantSpec(
    bg: AppColors.ink,
    fg: Colors.white,
    shadow: const [
      BoxShadow(color: Color(0x0F000000), blurRadius: 8, offset: Offset(0, 2)),
      BoxShadow(color: Color(0x0D000000), blurRadius: 20, offset: Offset(0, 6)),
    ],
  ),
};

/// Pill-shaped action button with primary/secondary/outline/ghost/dark
/// variants, loading spinner and press-scale feedback — ported from `Button`.
class PfButton extends StatefulWidget {
  const PfButton({
    super.key,
    required this.label,
    this.variant = PfButtonVariant.primary,
    this.size = PfButtonSize.lg,
    this.loading = false,
    this.disabled = false,
    this.onPressed,
    this.icon,
    this.full = true,
  });

  final String label;
  final PfButtonVariant variant;
  final PfButtonSize size;
  final bool loading;
  final bool disabled;
  final VoidCallback? onPressed;
  final String? icon;
  final bool full;

  @override
  State<PfButton> createState() => _PfButtonState();
}

class _PfButtonState extends State<PfButton> {
  bool _pressed = false;

  bool get _isOff => widget.disabled || widget.loading;

  void _setPressed(bool value) {
    if (_isOff) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final sizeSpec = _sizes[widget.size]!;
    final variantSpec = _variants[widget.variant]!;

    final opacity = widget.loading ? 0.78 : (widget.disabled ? 0.5 : 1.0);

    Widget content;
    if (widget.loading) {
      content = PfSpinner(
        size: 18,
        color: variantSpec.bg == Colors.transparent || widget.variant == PfButtonVariant.ghost
            ? AppColors.orange
            : Colors.white,
      );
    } else {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.icon != null) ...[
            PfIcon(widget.icon!, size: 20, weight: 2, color: variantSpec.fg),
            const SizedBox(width: 9),
          ],
          Text(
            widget.label,
            style: AppText.style(
              size: sizeSpec.fontSize,
              weight: FontWeight.w700,
              letterSpacingEm: -0.01,
              color: variantSpec.fg,
            ),
          ),
        ],
      );
    }

    return GestureDetector(
      onTap: _isOff ? null : widget.onPressed,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? 0.975 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: AnimatedOpacity(
          opacity: opacity,
          duration: const Duration(milliseconds: 200),
          child: Container(
            width: widget.full ? double.infinity : null,
            height: sizeSpec.height,
            padding: EdgeInsets.symmetric(horizontal: sizeSpec.hPadding),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: variantSpec.bg,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: variantSpec.border,
              boxShadow: _pressed ? null : variantSpec.shadow,
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}
