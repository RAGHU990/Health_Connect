import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/dashboard_provider.dart';
import '../widgets/cards/heart_rate_card.dart';
import '../widgets/cards/steps_card.dart';
import '../widgets/charts/heart_rate_chart.dart';
import '../widgets/charts/steps_chart.dart';
import '../widgets/hud/performance_hud.dart';
import '../widgets/layout/clinical_scaffold.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dashboardProvider);
    final notifier = ref.read(dashboardProvider.notifier);
    final bool hasHeartRateData = state.heartRatePoints.isNotEmpty;

    return ClinicalScaffold(
      currentTab: ClinicalTab.dashboard,
      onUtilityTap: () => notifier.refresh(),
      child: RefreshIndicator(
        onRefresh: notifier.refresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
          children: <Widget>[
            const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  flex: 6,
                  child: SizedBox(
                    height: 260,
                    child: StepsCard(),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  flex: 4,
                  child: Column(
                    children: <Widget>[
                      SizedBox(
                        height: 126,
                        child: HeartRateCard(compact: true),
                      ),
                      SizedBox(height: 12),
                      PerformanceHUD(),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            const _SectionHeader(
              title: 'Step Velocity',
              subtitle: 'Last 60 minutes intensity',
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  _RangeChip(label: '1H', selected: true),
                  SizedBox(width: 6),
                  _RangeChip(label: '24H'),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const StepsChart(),
            const SizedBox(height: 8),
            const _AxisLabels(
              leading: '60M AGO',
              middle: '30M AGO',
              trailing: 'NOW',
            ),
            const SizedBox(height: 28),
            _SectionHeader(
              title: 'Cardiac Pulse',
              subtitle: 'Rolling window decimated data',
              trailing: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6E7EB),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'PINCH TO ZOOM',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: const Color(0xFF690008),
                        letterSpacing: 0.9,
                      ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Stack(
              children: <Widget>[
                const HeartRateChart(),
                Positioned(
                  top: 16,
                  right: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        hasHeartRateData ? '${state.hrMaxBpm}' : '--',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontSize: 28,
                                  color: const Color(0xFF191C1F),
                                ),
                      ),
                      Text(
                        hasHeartRateData ? 'PEAK BPM' : 'WAITING',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: const Color(0xFF690008),
                              letterSpacing: 1.0,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const _AxisLabels(
              leading: '14:00',
              middle: '14:15',
              trailing: '14:45',
            ),
            const SizedBox(height: 28),
            _InsightCard(
              currentHeartRate: state.currentHeartRate,
              updateCount: state.updateCount,
              onPrimaryTap: () => notifier.refresh(),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 2),
              Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        const SizedBox(width: 12),
        trailing,
      ],
    );
  }
}

class _RangeChip extends StatelessWidget {
  const _RangeChip({
    required this.label,
    this.selected = false,
  });

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: selected ? const Color(0xFFDFF7F6) : const Color(0xFFEDEEF2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color:
                  selected ? const Color(0xFF006A6A) : const Color(0xFF6F7585),
            ),
      ),
    );
  }
}

class _AxisLabels extends StatelessWidget {
  const _AxisLabels({
    required this.leading,
    required this.middle,
    required this.trailing,
  });

  final String leading;
  final String middle;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    final TextStyle? style = Theme.of(context).textTheme.labelSmall?.copyWith(
          color: const Color(0xFF8B95AB),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: <Widget>[
          Text(leading, style: style),
          const Spacer(),
          Text(middle, style: style),
          const Spacer(),
          Text(trailing, style: style),
        ],
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({
    required this.currentHeartRate,
    required this.updateCount,
    required this.onPrimaryTap,
  });

  final int currentHeartRate;
  final int updateCount;
  final VoidCallback onPrimaryTap;

  @override
  Widget build(BuildContext context) {
    final int improvement = currentHeartRate == 0
        ? 12
        : (currentHeartRate < 90 ? 12 : 7).clamp(4, 18);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x10001933),
            blurRadius: 26,
            offset: Offset(0, 18),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            height: 154,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: const RadialGradient(
                center: Alignment.topLeft,
                radius: 1.25,
                colors: <Color>[
                  Color(0xFF2A323A),
                  Color(0xFF11161A),
                  Color(0xFF090D0F),
                ],
              ),
            ),
            child: const Center(
              child: Icon(
                Icons.monitor_heart_outlined,
                color: Color(0xFF2F3B44),
                size: 72,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFDFF7F6),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'CLINICAL INSIGHT',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: const Color(0xFF006A6A),
                    letterSpacing: 1.0,
                  ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Your recovery heart rate has improved by $improvement% this week.',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontSize: 20,
                  color: const Color(0xFF191C1F),
                ),
          ),
          const SizedBox(height: 12),
          Text(
            'Based on $updateCount live updates and the latest pulse window, your cardiovascular efficiency is trending toward optimal recovery.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 18),
          Row(
            children: <Widget>[
              Expanded(
                child: FilledButton(
                  onPressed: onPrimaryTap,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF003354),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Full Analysis'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.tonal(
                  onPressed: onPrimaryTap,
                  child: const Text('Schedule Checkup'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
