import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/dashboard_provider.dart';
import 'steps_card.dart';

class HeartRateCard extends ConsumerWidget {
  const HeartRateCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dashboardProvider);
    return MetricCard(
      title: 'Heart Rate',
      value:
          state.currentHeartRate == 0 ? '--' : '${state.currentHeartRate} bpm',
      accent: const Color(0xFFDC2626),
      icon: Icons.favorite,
    );
  }
}
