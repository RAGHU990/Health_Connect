import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/decimation_utils.dart';
import '../../providers/dashboard_provider.dart';
import 'chart_painter_steps.dart';

class StepsChart extends ConsumerStatefulWidget {
  const StepsChart({super.key});

  @override
  ConsumerState<StepsChart> createState() => _StepsChartState();
}

class _StepsChartState extends ConsumerState<StepsChart> {
  static const EdgeInsets _plotPadding = EdgeInsets.fromLTRB(10, 10, 10, 12);
  Offset? _highlight;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dashboardProvider);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        const double height = 180;
        final Size chartSize = Size(constraints.maxWidth, height);
        final List<Offset> offsets = _mapToOffsets(
          state.stepPoints,
          chartSize,
        );
        final bool hasData = offsets.isNotEmpty;
        final Shader fillShader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0x26006A6A), Color(0x046FD7D6)],
        ).createShader(Offset.zero & chartSize);

        return GestureDetector(
          onTapUp: hasData
              ? (TapUpDetails details) {
                  setState(() {
                    _highlight =
                        _nearestOffset(offsets, details.localPosition.dx);
                  });
                }
              : null,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: Color(0x10001933),
                  blurRadius: 24,
                  offset: Offset(0, 16),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
              child: SizedBox(
                height: height,
                width: double.infinity,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: hasData
                      ? CustomPaint(
                          painter: StepsChartPainter(
                            points: offsets,
                            highlight: _highlight,
                            fillShader: fillShader,
                          ),
                        )
                      : const _EmptyChartState(
                          icon: Icons.directions_walk_rounded,
                          title: 'No step data yet',
                          message:
                              'Grant access or enable SimSource in Debug to start the 60-minute graph.',
                        ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  List<Offset> _mapToOffsets(List<ChartPoint> points, Size size) {
    if (points.isEmpty) {
      return const <Offset>[];
    }
    final Rect plotRect = Rect.fromLTWH(
      _plotPadding.left,
      _plotPadding.top,
      (size.width - _plotPadding.horizontal).clamp(1.0, double.infinity),
      (size.height - _plotPadding.vertical).clamp(1.0, double.infinity),
    );
    final double minX = points.first.x;
    final double maxX = points.last.x == minX ? minX + 1 : points.last.x;
    double minY = points.map((ChartPoint p) => p.y).reduce(min);
    double maxY = points.map((ChartPoint p) => p.y).reduce(max);
    if (maxY == minY) {
      maxY += 1;
      minY -= 1;
    }

    return points.map((ChartPoint point) {
      final double dx =
          plotRect.left + (((point.x - minX) / (maxX - minX)) * plotRect.width);
      final double dy = plotRect.bottom -
          (((point.y - minY) / (maxY - minY)) * plotRect.height);
      return Offset(
        dx.clamp(plotRect.left, plotRect.right).toDouble(),
        dy.clamp(plotRect.top, plotRect.bottom).toDouble(),
      );
    }).toList();
  }

  Offset? _nearestOffset(List<Offset> offsets, double targetX) {
    if (offsets.isEmpty) {
      return null;
    }
    Offset selected = offsets.first;
    double distance = (selected.dx - targetX).abs();
    for (final Offset value in offsets.skip(1)) {
      final double nextDistance = (value.dx - targetX).abs();
      if (nextDistance < distance) {
        selected = value;
        distance = nextDistance;
      }
    }
    return selected;
  }
}

class _EmptyChartState extends StatelessWidget {
  const _EmptyChartState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFFDFEFF), Color(0xFFF7F9FC)],
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFDFF7F6),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: const Color(0xFF006A6A)),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: textTheme.titleSmall?.copyWith(
                  color: const Color(0xFF191C1F),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                message,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF6F7585),
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
