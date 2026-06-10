import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_text.dart';
import '../pf_icon.dart';

/// Pull-to-refresh + infinite-scroll list host, ported from `ScrollView`.
///
/// Pull-to-refresh uses Flutter's native [RefreshIndicator]; reaching within
/// [reachOffset] of the bottom invokes [onReachEnd] (e.g. to load the next page).
class PfScrollView extends StatefulWidget {
  const PfScrollView({
    super.key,
    required this.children,
    this.onRefresh,
    this.onReachEnd,
    this.reachOffset = 220,
    this.padTop = 0,
    this.padBottom = 28,
    this.padX = 20,
  });

  final List<Widget> children;
  final Future<void> Function()? onRefresh;
  final VoidCallback? onReachEnd;
  final double reachOffset;
  final double padTop;
  final double padBottom;
  final double padX;

  @override
  State<PfScrollView> createState() => _PfScrollViewState();
}

class _PfScrollViewState extends State<PfScrollView> {
  final _controller = ScrollController();
  bool _showUpdated = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  @override
  void dispose() {
    _controller.removeListener(_onScroll);
    _controller.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (widget.onReachEnd == null || !_controller.hasClients) return;
    final pos = _controller.position;
    if (pos.maxScrollExtent - pos.pixels < widget.reachOffset) {
      widget.onReachEnd!();
    }
  }

  Future<void> _handleRefresh() async {
    await widget.onRefresh!();
    if (!mounted) return;
    setState(() => _showUpdated = true);
    await Future.delayed(const Duration(milliseconds: 850));
    if (mounted) setState(() => _showUpdated = false);
  }

  @override
  Widget build(BuildContext context) {
    final content = ListView(
      controller: _controller,
      padding: EdgeInsets.fromLTRB(widget.padX, widget.padTop, widget.padX, widget.padBottom),
      children: [
        if (_showUpdated) const PfUpdatedPill(),
        ...widget.children,
      ],
    );

    if (widget.onRefresh == null) return content;

    return RefreshIndicator(
      onRefresh: _handleRefresh,
      color: AppColors.orange,
      child: content,
    );
  }
}

/// "Updated just now" pill shown briefly after a refresh, ported from `UpdatedPill`.
class PfUpdatedPill extends StatelessWidget {
  const PfUpdatedPill({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
          decoration: BoxDecoration(color: AppColors.greenSoft, borderRadius: BorderRadius.circular(AppRadius.pill)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const PfIcon('check', size: 12, weight: 3, color: AppColors.green),
              const SizedBox(width: 5),
              Text('Updated just now', style: AppText.style(size: 11.5, weight: FontWeight.w700, color: AppColors.green)),
            ],
          ),
        ),
      ),
    );
  }
}
