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
  Offset? _highlight;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dashboardProvider);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        const double height = 180;
        final List<Offset> offsets = _mapToOffsets(
          state.stepPoints,
          Size(constraints.maxWidth, height),
        );

        return GestureDetector(
          onTapUp: (TapUpDetails details) {
            setState(() {
              _highlight = _nearestOffset(offsets, details.localPosition.dx);
            });
          },
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[Color(0xFFFFFCF7), Color(0xFFF4F7F1)],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: const Color(0xFFD7E0D9)),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: Color(0x120F172A),
                  blurRadius: 18,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
              child: SizedBox(
                height: height,
                width: double.infinity,
                child: CustomPaint(
                  painter: StepsChartPainter(
                    points: offsets,
                    highlight: _highlight,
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
    final double minX = points.first.x;
    final double maxX = points.last.x == minX ? minX + 1 : points.last.x;
    double minY = points.map((ChartPoint p) => p.y).reduce(min);
    double maxY = points.map((ChartPoint p) => p.y).reduce(max);
    if (maxY == minY) {
      maxY += 1;
      minY -= 1;
    }

    return points.map((ChartPoint point) {
      final double dx = ((point.x - minX) / (maxX - minX)) * size.width;
      final double dy =
          size.height - (((point.y - minY) / (maxY - minY)) * size.height);
      return Offset(dx, dy.clamp(0.0, size.height).toDouble());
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
