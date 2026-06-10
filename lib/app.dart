import 'package:flutter/material.dart';

import 'screens/clock_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_colors.dart';
import 'theme/app_text.dart';
import 'widgets/loading/pf_full_loader.dart';
import 'widgets/pf_app_header.dart';
import 'widgets/pf_tab_bar.dart';

enum _Stage { splash, login, booting, app }

/// The 5 bottom-tab destinations; any other id pushed via [_go] is treated
/// as a sub-screen on top of the active tab.
const _tabIds = {'home', 'leave', 'clock', 'file201', 'profile'};

/// Titles for sub-screens not yet implemented, ported from `SubScreen`'s map.
const _subScreenTitles = {
  'notifications': 'Notifications',
  'payslip': 'Payslip',
  'onboarding': 'Onboarding',
  'upload': 'Upload Document',
  'dtr': 'Daily Time Record',
  'leaveHistory': 'Leave History',
};

/// Root app shell: stage flow (splash → login → booting → app), bottom tab
/// navigation and a sub-screen stack pushed over the active tab — ported
/// from `App`.
class PeopleFlowApp extends StatefulWidget {
  const PeopleFlowApp({super.key});

  @override
  State<PeopleFlowApp> createState() => _PeopleFlowAppState();
}

class _PeopleFlowAppState extends State<PeopleFlowApp> {
  _Stage _stage = _Stage.splash;
  String _tab = 'home';
  final List<String> _stack = [];

  void _go(String id) {
    setState(() {
      if (_tabIds.contains(id)) {
        _stack.clear();
        _tab = id;
      } else {
        _stack.add(id);
      }
    });
  }

  void _back() {
    setState(() {
      if (_stack.isNotEmpty) _stack.removeLast();
    });
  }

  void _enterApp() {
    setState(() => _stage = _Stage.booting);
    Future.delayed(const Duration(milliseconds: 1700), () {
      if (mounted) setState(() => _stage = _Stage.app);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: switch (_stage) {
          _Stage.splash => SplashScreen(onStart: () => setState(() => _stage = _Stage.login)),
          _Stage.login => LoginScreen(onDone: _enterApp),
          _Stage.booting => SizedBox.expand(
              child: Stack(children: const [PfFullLoader(label: 'Setting things up…')]),
            ),
          _Stage.app => _buildApp(),
        },
      ),
    );
  }

  Widget _buildApp() {
    final current = _stack.isEmpty ? null : _stack.last;
    final content = current != null ? _SubScreen(id: current, onBack: _back) : _tabContent();

    return Column(
      children: [
        Expanded(child: content),
        if (current == null) PfTabBar(active: _tab, onChanged: _go),
      ],
    );
  }

  Widget _tabContent() {
    switch (_tab) {
      case 'home':
        return HomeScreen(onNavigate: _go);
      case 'clock':
        return ClockScreen(onNavigate: _go);
      default:
        final label = pfTabs.firstWhere((t) => t.id == _tab).label;
        return _ComingSoon(title: label);
    }
  }
}

/// Placeholder for a sub-screen pushed onto the stack, ported from `SubScreen`.
class _SubScreen extends StatelessWidget {
  const _SubScreen({required this.id, required this.onBack});

  final String id;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return _ComingSoon(title: _subScreenTitles[id] ?? 'Coming soon', onBack: onBack);
  }
}

/// Header + centered "Coming soon" message for screens not yet implemented.
class _ComingSoon extends StatelessWidget {
  const _ComingSoon({required this.title, this.onBack});

  final String title;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        PfAppHeader(title: title, onBack: onBack),
        Expanded(
          child: Center(
            child: Text('Coming soon', style: AppText.style(size: 15, weight: FontWeight.w600, color: AppColors.ink3)),
          ),
        ),
      ],
    );
  }
}
