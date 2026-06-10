import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/app_text.dart';
import '../widgets/dialogs/pf_dialog.dart';
import '../widgets/pf_app_header.dart';
import '../widgets/pf_badge.dart';
import '../widgets/pf_button.dart';
import '../widgets/pf_icon.dart';
import '../widgets/pf_icon_button.dart';

const _weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
const _months = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// Attendance / clock in-out screen, ported from `ClockScreen`.
class ClockScreen extends StatefulWidget {
  const ClockScreen({super.key, required this.onNavigate});

  final ValueChanged<String> onNavigate;

  @override
  State<ClockScreen> createState() => _ClockScreenState();
}

class _ClockScreenState extends State<ClockScreen> {
  Timer? _ticker;
  DateTime _now = DateTime.now();
  bool _clockedIn = false;
  bool _busy = false;
  String _method = 'selfie'; // selfie | qr

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String get _hour12 {
    final h = _now.hour % 12 == 0 ? 12 : _now.hour % 12;
    return '$h';
  }

  String get _minute => _now.minute.toString().padLeft(2, '0');
  String get _second => _now.second.toString().padLeft(2, '0');
  String get _period => _now.hour < 12 ? 'AM' : 'PM';
  String get _timeShort => '$_hour12:$_minute $_period';

  String get _dateStr {
    final weekday = _weekdays[_now.weekday - 1];
    final month = _months[_now.month - 1];
    return '$weekday, $month ${_now.day}';
  }

  Future<void> _handle() async {
    setState(() => _busy = true);
    await Future.delayed(const Duration(milliseconds: 1800));
    if (!mounted) return;
    setState(() => _busy = false);

    final nowIn = !_clockedIn;
    setState(() => _clockedIn = nowIn);

    if (nowIn) {
      PfDialogs.success(
        context,
        title: 'Clocked in!',
        message: 'At BGC Corporate Center · $_timeShort.',
        cta: 'Done',
      );
    } else {
      PfDialogs.success(
        context,
        title: 'Clocked out!',
        message: 'See you tomorrow — have a great rest!',
        cta: 'Done',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bg2,
      child: Column(
        children: [
          PfAppHeader(
            title: 'Attendance',
            subtitle: _dateStr,
            transparent: true,
            trailing: PfIconButton(icon: 'history', onPressed: () => widget.onNavigate('dtr')),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                _BigClock(
                  clockedIn: _clockedIn,
                  hour: _hour12,
                  minute: _minute,
                  second: _second,
                  period: _period,
                ),
                const SizedBox(height: 14),
                const _LocationCard(),
                const SizedBox(height: 22),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
                  child: Text('Verify with', style: AppText.style(size: 13, weight: FontWeight.w700, color: AppColors.ink2)),
                ),
                Row(
                  children: [
                    Expanded(
                      child: _MethodCard(
                        active: _method == 'selfie',
                        onTap: () => setState(() => _method = 'selfie'),
                        icon: 'camera',
                        title: 'Selfie',
                        sub: 'Front camera',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MethodCard(
                        active: _method == 'qr',
                        onTap: () => setState(() => _method = 'qr'),
                        icon: 'qr',
                        title: 'QR Scan',
                        sub: 'Office code',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _MethodPreview(method: _method),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            decoration: const BoxDecoration(
              color: AppColors.bg,
              border: Border(top: BorderSide(color: AppColors.line, width: 1)),
            ),
            child: PfButton(
              label: _clockedIn ? 'Clock Out' : 'Clock In',
              variant: _clockedIn ? PfButtonVariant.dark : PfButtonVariant.primary,
              loading: _busy,
              icon: _busy ? null : 'fingerprint',
              onPressed: _handle,
            ),
          ),
        ],
      ),
    );
  }
}

class _BigClock extends StatelessWidget {
  const _BigClock({
    required this.clockedIn,
    required this.hour,
    required this.minute,
    required this.second,
    required this.period,
  });

  final bool clockedIn;
  final String hour;
  final String minute;
  final String second;
  final String period;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
        decoration: const BoxDecoration(color: AppColors.bg, boxShadow: AppShadows.sm),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: -40,
              right: -40,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: clockedIn ? AppColors.green.withValues(alpha: 0.08) : AppColors.orange.withValues(alpha: 0.07),
                ),
              ),
            ),
            Column(
              children: [
                PfBadge(
                  color: clockedIn ? 'green' : 'orange',
                  dot: true,
                  label: clockedIn ? 'Clocked in · On Time' : 'Not clocked in',
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '$hour:$minute',
                      style: AppText.style(size: 52, weight: FontWeight.w800, letterSpacingEm: -0.03)
                          .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                    ),
                    Text(
                      ':$second',
                      style: AppText.style(size: 24, weight: FontWeight.w800, color: AppColors.ink4)
                          .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      period,
                      style: AppText.style(size: 20, weight: FontWeight.w700, color: AppColors.orange),
                    ),
                  ],
                ),
                if (clockedIn) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Clocked in at 8:56 AM · BGC office',
                    style: AppText.style(size: 14, weight: FontWeight.w600, color: AppColors.ink3),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// TweaksContext is not ported; location always renders the on-site
// (non-remote) defaults.
class _LocationCard extends StatelessWidget {
  const _LocationCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.sm,
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: AppColors.blueSoft, borderRadius: BorderRadius.circular(12)),
            alignment: Alignment.center,
            child: const PfIcon('pin', size: 21, weight: 2.1, color: AppColors.blue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('BGC Corporate Center', style: AppText.style(size: 14.5, weight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(
                  '5th Ave, Taguig · within geofence',
                  style: AppText.style(size: 12.5, weight: FontWeight.w500, color: AppColors.ink3),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const PfBadge(color: 'green', icon: 'check', label: 'Verified'),
        ],
      ),
    );
  }
}

class _MethodCard extends StatelessWidget {
  const _MethodCard({
    required this.active,
    required this.onTap,
    required this.icon,
    required this.title,
    required this.sub,
  });

  final bool active;
  final VoidCallback onTap;
  final String icon;
  final String title;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: active ? AppColors.orangeSoft : AppColors.bg,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: active ? AppColors.orange : AppColors.line, width: 1.6),
          boxShadow: AppShadows.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PfIcon(icon, size: 24, weight: 2, color: active ? AppColors.orange : AppColors.ink3),
            const SizedBox(height: 6),
            Text(title, style: AppText.style(size: 15, weight: FontWeight.w700)),
            Text(sub, style: AppText.style(size: 12, weight: FontWeight.w500, color: AppColors.ink3)),
          ],
        ),
      ),
    );
  }
}

class _MethodPreview extends StatelessWidget {
  const _MethodPreview({required this.method});

  final String method;

  @override
  Widget build(BuildContext context) {
    final selfie = method == 'selfie';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.sm,
      ),
      child: Column(
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: selfie ? AppColors.orangeSoft : AppColors.blueSoft,
              shape: selfie ? BoxShape.circle : BoxShape.rectangle,
              borderRadius: selfie ? null : BorderRadius.circular(16),
              border: Border.all(color: selfie ? AppColors.orange : AppColors.blue, width: 2.5),
            ),
            alignment: Alignment.center,
            child: PfIcon(
              selfie ? 'camera' : 'qr',
              size: selfie ? 36 : 40,
              weight: 1.8,
              color: selfie ? AppColors.orange : AppColors.blue,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            selfie ? 'Tap to take a selfie for face verification' : 'Point your camera at the office QR code',
            textAlign: TextAlign.center,
            style: AppText.style(size: 13.5, weight: FontWeight.w500, color: AppColors.ink3),
          ),
        ],
      ),
    );
  }
}
