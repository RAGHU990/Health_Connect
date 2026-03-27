import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/performance/performance_monitor.dart';

class PerformanceHUD extends ConsumerWidget {
  const PerformanceHUD({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final PerformanceStats stats = ref.watch(performanceMonitorProvider);
    return Positioned(
      top: 8,
      right: 8,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.74),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              _HudRow(
                key: const Key('hud_fps'),
                label: 'FPS',
                value: stats.fps.toStringAsFixed(1),
                good: stats.fps >= 55,
              ),
              _HudRow(
                key: const Key('hud_build'),
                label: 'Build',
                value: '${stats.avgBuildMs.toStringAsFixed(1)}ms',
                good: stats.avgBuildMs <= 8,
              ),
              _HudRow(
                key: const Key('hud_paint'),
                label: 'Paint',
                value: '${stats.lastPaintMs.toStringAsFixed(1)}ms',
                good: stats.lastPaintMs <= 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HudRow extends StatelessWidget {
  const _HudRow({
    required super.key,
    required this.label,
    required this.value,
    required this.good,
  });

  final String label;
  final String value;
  final bool good;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: key,
      child: Text(
        '$label: $value',
        style: TextStyle(
          color: good ? Colors.greenAccent : Colors.redAccent,
          fontSize: 11,
          fontFamily: 'monospace',
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
