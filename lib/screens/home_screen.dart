import 'dart:async';

import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/app_text.dart';
import '../widgets/loading/pf_scroll_view.dart';
import '../widgets/loading/pf_skeleton.dart';
import '../widgets/pf_avatar.dart';
import '../widgets/pf_card.dart';
import '../widgets/pf_icon.dart';
import '../widgets/pf_icon_button.dart';
import '../widgets/pf_section_header.dart';

/// Home dashboard, ported from `HomeScreen`.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onNavigate});

  /// Navigates to a destination id: notifications, clock, leave, payslip,
  /// file201, onboarding.
  final ValueChanged<String> onNavigate;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _loading = true;
  bool _balLoading = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => _loading = false);
    });
  }

  Future<void> _refresh() async {
    await Future.delayed(const Duration(milliseconds: 1300));
  }

  Future<void> _refreshBalance() async {
    setState(() => _balLoading = true);
    await Future.delayed(const Duration(milliseconds: 1100));
    if (mounted) setState(() => _balLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return PfScrollView(
      onRefresh: _refresh,
      padX: 0,
      padBottom: 20,
      children: [
        _buildGreeting(),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _loading ? const _AttnSkeleton() : _AttnCard(onClock: () => widget.onNavigate('clock')),
              const SizedBox(height: 18),
              _buildQuickActions(),
              if (!_loading) ...[
                const SizedBox(height: 18),
                _buildPendingBanner(),
              ],
              const SizedBox(height: 18),
              _buildLeaveBalance(),
              if (!_loading) ...[
                const SizedBox(height: 18),
                _buildToday(),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGreeting() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const PfIcon('sun', size: 16, weight: 2, color: AppColors.orange),
                  const SizedBox(width: 6),
                  Text('Good morning', style: AppText.style(size: 14, weight: FontWeight.w600, color: AppColors.ink3)),
                ],
              ),
              const SizedBox(height: 3),
              Text('${me.firstName} 👋', style: AppText.style(size: 25, weight: FontWeight.w800, letterSpacingEm: -0.03)),
            ],
          ),
          Row(
            children: [
              PfIconButton(icon: 'bell', badge: true, onPressed: () => widget.onNavigate('notifications')),
              const SizedBox(width: 8),
              PfAvatar(name: me.name, size: 42),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PfSectionHeader(title: 'Quick actions'),
        if (_loading)
          const Column(
            children: [
              Row(
                children: [
                  Expanded(child: _QuickSkeleton()),
                  SizedBox(width: 12),
                  Expanded(child: _QuickSkeleton()),
                ],
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _QuickSkeleton()),
                  SizedBox(width: 12),
                  Expanded(child: _QuickSkeleton()),
                ],
              ),
            ],
          )
        else
          Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _QuickAction(
                      icon: 'fingerprint',
                      color: 'orange',
                      title: 'Clock In',
                      sub: 'Start your day',
                      onTap: () => widget.onNavigate('clock'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickAction(
                      icon: 'calendar',
                      color: 'blue',
                      title: 'File Leave',
                      sub: '3 days left',
                      onTap: () => widget.onNavigate('leave'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _QuickAction(
                      icon: 'receipt',
                      color: 'green',
                      title: 'View Payslip',
                      sub: 'May 16–31',
                      onTap: () => widget.onNavigate('payslip'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickAction(
                      icon: 'folder',
                      color: 'orange',
                      title: 'My 201',
                      sub: 'Profile & docs',
                      onTap: () => widget.onNavigate('file201'),
                    ),
                  ),
                ],
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildPendingBanner() {
    return PfCard(
      padding: EdgeInsets.zero,
      onTap: () => widget.onNavigate('onboarding'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment(-1, -0.3),
            end: Alignment(1, 0.3),
            colors: [AppColors.orangeSoft, Colors.white],
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(color: AppColors.orange, borderRadius: BorderRadius.circular(14)),
              alignment: Alignment.center,
              child: const PfIcon('upload', size: 23, weight: 2.2, color: Colors.white),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Finish onboarding', style: AppText.style(size: 15, weight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(
                    '2 documents need your action',
                    style: AppText.style(size: 13, weight: FontWeight.w500, color: AppColors.ink3),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const PfIcon('chevronRight', size: 20, weight: 2.2, color: AppColors.ink4),
          ],
        ),
      ),
    );
  }

  Widget _buildLeaveBalance() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PfSectionHeader(
          title: 'Leave balance',
          loading: _balLoading,
          action: _balLoading ? null : 'Refresh',
          onAction: _refreshBalance,
        ),
        _loading ? _buildBalanceSkeleton() : _buildBalanceCard(),
      ],
    );
  }

  Widget _buildBalanceSkeleton() {
    return PfCard(
      child: Row(
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  FractionallySizedBox(widthFactor: 0.6, child: PfSkel(height: 22)),
                  SizedBox(height: 8),
                  FractionallySizedBox(widthFactor: 0.8, child: PfSkel(height: 11)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBalanceCard() {
    return PfCard(
      child: Row(
        children: [
          for (var i = 0; i < leaveBalances.length; i++)
            Expanded(
              child: Container(
                padding: EdgeInsets.only(left: i > 0 ? 16 : 0),
                decoration: i > 0
                    ? const BoxDecoration(border: Border(left: BorderSide(color: AppColors.line)))
                    : null,
                child: AnimatedOpacity(
                  opacity: _balLoading ? 0.4 : 1,
                  duration: const Duration(milliseconds: 200),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      RichText(
                        text: TextSpan(
                          style: AppText.style(
                            size: 23,
                            weight: FontWeight.w800,
                            color: _balanceColor(leaveBalances[i].color),
                          ),
                          children: [
                            TextSpan(text: '${leaveBalances[i].total - leaveBalances[i].used}'),
                            TextSpan(
                              text: '/${leaveBalances[i].total}',
                              style: AppText.style(size: 13, weight: FontWeight.w700, color: AppColors.ink4),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        leaveBalances[i].type,
                        style: AppText.style(size: 12.5, weight: FontWeight.w600, color: AppColors.ink3),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Color _balanceColor(String key) {
    switch (key) {
      case 'orange':
        return AppColors.orange;
      case 'blue':
        return AppColors.blue;
      case 'green':
        return AppColors.green;
      default:
        return AppColors.ink;
    }
  }

  Widget _buildToday() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PfSectionHeader(title: 'Today'),
        const PfCard(
          flat: true,
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _ScheduleRow(
                icon: 'clock',
                color: 'green',
                title: 'Shift 9:00 AM – 6:00 PM',
                sub: 'Regular · BGC office',
              ),
              Divider(height: 1, thickness: 1, indent: 16, endIndent: 16, color: AppColors.line),
              _ScheduleRow(
                icon: 'calendar',
                color: 'orange',
                title: 'Design sync · 2:00 PM',
                sub: 'Meeting room Aurora',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Live attendance status card with clock-in/out CTA, ported from `AttnCard`.
class _AttnCard extends StatefulWidget {
  const _AttnCard({required this.onClock});

  final VoidCallback onClock;

  @override
  State<_AttnCard> createState() => _AttnCardState();
}

class _AttnCardState extends State<_AttnCard> {
  DateTime _now = DateTime.now();
  Timer? _ticker;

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

  String get _time {
    final hour24 = _now.hour;
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final minute = _now.minute.toString().padLeft(2, '0');
    final period = hour24 < 12 ? 'AM' : 'PM';
    return '$hour12:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    // TweaksContext is not ported; AttnCard always renders the "on time,
    // on-site" defaults (status='On Time', workMode != 'remote').
    const status = 'On Time';
    const inTime = '8:56 AM';

    return PfCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(gradient: AppColors.orangeGradient),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "You're clocked in",
                          style: AppText.style(size: 13, weight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.9)),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _time,
                          style: AppText.style(
                            size: 30,
                            weight: FontWeight.w800,
                            letterSpacingEm: -0.02,
                            color: Colors.white,
                          ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            status,
                            style: AppText.style(size: 11.5, weight: FontWeight.w700, letterSpacingEm: 0.01, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Row(
                  children: [
                    _AttnStat(label: 'CLOCK IN', value: inTime),
                    SizedBox(width: 18),
                    _AttnStat(label: 'WORKED', value: '4h 12m'),
                    SizedBox(width: 18),
                    _AttnStat(label: 'LOCATION', value: 'BGC'),
                  ],
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: widget.onClock,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(13),
              color: Colors.white,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Clock out',
                    style: AppText.style(size: 14.5, weight: FontWeight.w700, color: AppColors.orange),
                  ),
                  const SizedBox(width: 6),
                  const PfIcon('arrowRight', size: 17, weight: 2.4, color: AppColors.orange),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AttnStat extends StatelessWidget {
  const _AttnStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: AppText.style(size: 11.5, weight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.85))),
        const SizedBox(height: 2),
        Text(value, style: AppText.style(size: 15, weight: FontWeight.w700, color: Colors.white)),
      ],
    );
  }
}

/// Skeleton placeholder for [_AttnCard], ported from `AttnSkeleton`.
class _AttnSkeleton extends StatelessWidget {
  const _AttnSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(AppRadius.lg), boxShadow: AppShadows.sm),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  PfSkel(width: 90, height: 11),
                  SizedBox(height: 10),
                  PfSkel(width: 130, height: 28),
                ],
              ),
              PfSkel(width: 70, height: 26, radius: AppRadius.pill),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: const [
              _AttnStatSkeleton(),
              SizedBox(width: 22),
              _AttnStatSkeleton(),
              SizedBox(width: 22),
              _AttnStatSkeleton(),
            ],
          ),
        ],
      ),
    );
  }
}

class _AttnStatSkeleton extends StatelessWidget {
  const _AttnStatSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        PfSkel(width: 50, height: 10),
        SizedBox(height: 7),
        PfSkel(width: 56, height: 14),
      ],
    );
  }
}

/// Quick-action tile, ported from `QuickAction`.
class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.color,
    required this.title,
    required this.sub,
    required this.onTap,
  });

  final String icon;
  final String color;
  final String title;
  final String sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = AppColors.badge(color);
    return PfCard(
      onTap: onTap,
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(13)),
            alignment: Alignment.center,
            child: PfIcon(icon, size: 23, weight: 2.1, color: fg),
          ),
          const SizedBox(height: 12),
          Text(title, style: AppText.style(size: 15.5, weight: FontWeight.w700, letterSpacingEm: -0.01)),
          const SizedBox(height: 2),
          Text(sub, style: AppText.style(size: 12.5, weight: FontWeight.w500, color: AppColors.ink3)),
        ],
      ),
    );
  }
}

/// Skeleton placeholder for [_QuickAction], ported from `QuickSkeleton`.
class _QuickSkeleton extends StatelessWidget {
  const _QuickSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(AppRadius.lg), boxShadow: AppShadows.sm),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          PfSkel(width: 44, height: 44, radius: 13),
          SizedBox(height: 12),
          FractionallySizedBox(widthFactor: 0.7, child: PfSkel(height: 14)),
          SizedBox(height: 7),
          FractionallySizedBox(widthFactor: 0.5, child: PfSkel(height: 11)),
        ],
      ),
    );
  }
}

/// One row of today's schedule, ported from `ScheduleRow`.
class _ScheduleRow extends StatelessWidget {
  const _ScheduleRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.sub,
  });

  final String icon;
  final String color;
  final String title;
  final String sub;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = AppColors.badge(color);
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(11)),
            alignment: Alignment.center,
            child: PfIcon(icon, size: 19, weight: 2.1, color: fg),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: AppText.style(size: 14.5, weight: FontWeight.w700)),
                const SizedBox(height: 1),
                Text(sub, style: AppText.style(size: 12.5, weight: FontWeight.w500, color: AppColors.ink3)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
