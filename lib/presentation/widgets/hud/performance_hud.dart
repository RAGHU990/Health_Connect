import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/performance/performance_monitor.dart';

class PerformanceHUD extends ConsumerWidget {
  const PerformanceHUD({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final PerformanceStats stats = ref.watch(performanceMonitorProvider);
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFF17342F).withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF315D56)),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x220F172A),
              blurRadius: 14,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                'Perf HUD',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: const Color(0xFFBFD7CF),
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
              ),
              const SizedBox(height: 2),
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
          color: good ? const Color(0xFF82F5C4) : const Color(0xFFFF8F87),
          fontSize: 10.5,
          fontFamily: 'monospace',
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
