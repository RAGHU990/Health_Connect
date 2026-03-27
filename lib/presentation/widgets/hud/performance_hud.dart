import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/performance/performance_monitor.dart';

class PerformanceHUD extends ConsumerWidget {
  const PerformanceHUD({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final PerformanceStats stats = ref.watch(performanceMonitorProvider);
    return IgnorePointer(
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF2F4FA),
          borderRadius: BorderRadius.circular(16),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x0D001933),
              blurRadius: 20,
              offset: Offset(0, 14),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'SYSTEM PERFORMANCE',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: const Color(0xFF6F7585),
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                    ),
              ),
              const SizedBox(height: 12),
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
      child: Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text.rich(
          TextSpan(
            children: <InlineSpan>[
              TextSpan(
                text: '$label  ',
                style: const TextStyle(
                  color: Color(0xFF6F7585),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.8,
                ),
              ),
              TextSpan(
                text: value,
                style: TextStyle(
                  color:
                      good ? const Color(0xFF006A6A) : const Color(0xFFB10018),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
