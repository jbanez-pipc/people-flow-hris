import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_shadows.dart';
import '../../theme/app_text.dart';
import '../pf_button.dart';
import '../pf_icon.dart';

enum PfDialogType { success, error, info, confirm }

class _DialogStyle {
  const _DialogStyle(this.color, this.soft, this.icon);
  final Color color;
  final Color soft;
  final String icon;
}

const _dialogStyles = {
  PfDialogType.success: _DialogStyle(AppColors.green, AppColors.greenSoft, 'checkCircle'),
  PfDialogType.error: _DialogStyle(AppColors.red, AppColors.redSoft, 'x'),
  PfDialogType.info: _DialogStyle(AppColors.blue, AppColors.blueSoft, 'bell'),
  PfDialogType.confirm: _DialogStyle(AppColors.orange, AppColors.orangeSoft, 'fileText'),
};

/// Modal feedback dialogs (success / error / info / confirm), ported from
/// `DialogProvider` + `DialogView`.
///
/// Usage: `PfDialogs.success(context, title: 'Leave filed!', message: '...', cta: 'View history', onCta: () { ... });`
class PfDialogs {
  PfDialogs._();

  static Future<void> success(
    BuildContext context, {
    required String title,
    String? message,
    String cta = 'Done',
    VoidCallback? onCta,
  }) {
    return _show(context, type: PfDialogType.success, title: title, message: message, cta: cta, onCta: onCta);
  }

  static Future<void> error(
    BuildContext context, {
    required String title,
    String? message,
    String cta = 'Try again',
    VoidCallback? onCta,
  }) {
    return _show(context, type: PfDialogType.error, title: title, message: message, cta: cta, onCta: onCta);
  }

  static Future<void> info(
    BuildContext context, {
    required String title,
    String? message,
    String cta = 'Got it',
    VoidCallback? onCta,
  }) {
    return _show(context, type: PfDialogType.info, title: title, message: message, cta: cta, onCta: onCta);
  }

  static Future<void> confirm(
    BuildContext context, {
    required String title,
    String? message,
    String cta = 'Confirm',
    String secondary = 'Cancel',
    VoidCallback? onConfirm,
    VoidCallback? onSecondary,
  }) {
    return _show(
      context,
      type: PfDialogType.confirm,
      title: title,
      message: message,
      cta: cta,
      onCta: onConfirm,
      secondary: secondary,
      onSecondary: onSecondary,
      required: true,
    );
  }

  static Future<void> _show(
    BuildContext context, {
    required PfDialogType type,
    required String title,
    String? message,
    required String cta,
    VoidCallback? onCta,
    String? secondary,
    VoidCallback? onSecondary,
    bool required = false,
  }) {
    final style = _dialogStyles[type]!;
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: !required,
      barrierLabel: 'Dismiss',
      barrierColor: const Color(0x6B141414),
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: _PfDialogCard(
              style: style,
              title: title,
              message: message,
              cta: cta,
              onCta: onCta,
              secondary: secondary,
              onSecondary: onSecondary,
              isError: type == PfDialogType.error,
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final pop = CurvedAnimation(parent: animation, curve: Curves.easeOutBack);
        return Opacity(
          opacity: animation.value.clamp(0.0, 1.0),
          child: Transform.scale(scale: 0.92 + 0.08 * pop.value, child: child),
        );
      },
    );
  }
}

class _PfDialogCard extends StatelessWidget {
  const _PfDialogCard({
    required this.style,
    required this.title,
    required this.message,
    required this.cta,
    required this.onCta,
    required this.secondary,
    required this.onSecondary,
    required this.isError,
  });

  final _DialogStyle style;
  final String title;
  final String? message;
  final String cta;
  final VoidCallback? onCta;
  final String? secondary;
  final VoidCallback? onSecondary;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: AppShadows.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(color: style.soft, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: PfIcon(style.icon, size: 34, weight: 2.4, color: style.color),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppText.style(size: 20, weight: FontWeight.w800, letterSpacingEm: -0.02),
            ),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: AppText.style(size: 14.5, weight: FontWeight.w500, color: AppColors.ink3, height: 1.5),
              ),
            ],
            const SizedBox(height: 22),
            PfButton(
              label: cta,
              variant: isError ? PfButtonVariant.dark : PfButtonVariant.primary,
              size: PfButtonSize.md,
              onPressed: () {
                Navigator.of(context).pop();
                onCta?.call();
              },
            ),
            if (secondary != null) ...[
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () {
                  Navigator.of(context).pop();
                  onSecondary?.call();
                },
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    secondary!,
                    style: AppText.style(size: 14.5, weight: FontWeight.w700, color: AppColors.ink3),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
