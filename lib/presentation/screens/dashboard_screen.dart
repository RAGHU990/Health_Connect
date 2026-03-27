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
          DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  Color(0xFFF8F4EC),
                  Color(0xFFF2F7F1),
                  Color(0xFFE8F0EE),
                ],
              ),
            ),
            child: RefreshIndicator(
              onRefresh: ref.read(dashboardProvider.notifier).refresh,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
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
                      'Steps · last 60 min',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    const StepsChart(),
                    const SizedBox(height: 24),
                    Row(
                      children: <Widget>[
                        Text(
                          'Heart Rate',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.only(left: 14, right: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: const Color(0xFFD1DBD5)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                'Smooth',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              Switch(
                                key: const Key('ma_toggle'),
                                value: state.movingAverageEnabled,
                                onChanged: ref
                                    .read(dashboardProvider.notifier)
                                    .toggleMovingAverage,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const HeartRateChart(),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFD4DFD7)),
                      ),
                      child: Text(
                        'Updates: ${state.updateCount}${state.lastUpdated == null ? '' : '  |  ${state.lastUpdated}'}',
                        key: const Key('update_counter'),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Positioned(
            right: 16,
            bottom: 18,
            child: PerformanceHUD(),
          ),
        ],
      ),
    );
  }
}
