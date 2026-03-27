import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/dashboard_provider.dart';
import '../widgets/cards/heart_rate_card.dart';
import '../widgets/cards/steps_card.dart';
import '../widgets/charts/heart_rate_chart.dart';
import '../widgets/charts/steps_chart.dart';
import '../widgets/hud/performance_hud.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dashboardProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Health Dashboard'),
        actions: <Widget>[
          if (!kReleaseMode)
            IconButton(
              icon: const Icon(Icons.bug_report_outlined),
              onPressed: () => Navigator.of(context).pushNamed('/debug'),
            ),
        ],
      ),
      body: Stack(
        children: <Widget>[
          RefreshIndicator(
            onRefresh: ref.read(dashboardProvider.notifier).refresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Row(
                    children: <Widget>[
                      Expanded(child: StepsCard()),
                      SizedBox(width: 12),
                      Expanded(child: HeartRateCard()),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Steps - Last 60 min',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  const StepsChart(),
                  const SizedBox(height: 24),
                  Row(
                    children: <Widget>[
                      Text(
                        'Heart Rate',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const Spacer(),
                      Text(
                        'Smoothing',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(width: 8),
                      Switch(
                        key: const Key('ma_toggle'),
                        value: state.movingAverageEnabled,
                        onChanged: ref
                            .read(dashboardProvider.notifier)
                            .toggleMovingAverage,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const HeartRateChart(),
                  const SizedBox(height: 12),
                  Text(
                    'Updates: ${state.updateCount}${state.lastUpdated == null ? '' : '  |  ${state.lastUpdated}'}',
                    key: const Key('update_counter'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
          const PerformanceHUD(),
        ],
      ),
    );
  }
}
