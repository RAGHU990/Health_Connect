import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/decimation_utils.dart';
import '../../providers/dashboard_provider.dart';
import 'chart_painter_hr.dart';

class HeartRateChart extends ConsumerStatefulWidget {
  const HeartRateChart({super.key});

  @override
  ConsumerState<HeartRateChart> createState() => _HeartRateChartState();
}

class _HeartRateChartState extends ConsumerState<HeartRateChart> {
  double _scale = 1;
  double _scaleStart = 1;
  double _offsetX = 0;
  double _offsetXStart = 0;
  Offset? _tooltip;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dashboardProvider);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        const double height = 180;
        final Size size = Size(constraints.maxWidth, height);
        final List<Offset> points = _mapToOffsets(state.heartRatePoints, size);

        return GestureDetector(
          onScaleStart: (ScaleStartDetails details) {
            _scaleStart = _scale;
            _offsetXStart = _offsetX - details.localFocalPoint.dx;
          },
          onScaleUpdate: (ScaleUpdateDetails details) {
            setState(() {
              _scale = (_scaleStart * details.scale).clamp(1.0, 5.0).toDouble();
              final double maxPan = size.width * (_scale - 1);
              _offsetX = (details.localFocalPoint.dx + _offsetXStart)
                  .clamp(-maxPan, 0.0)
                  .toDouble();
              _tooltip = _nearestOffset(points, details.localFocalPoint.dx);
            });
          },
          onTapUp: (TapUpDetails details) {
            setState(() {
              _tooltip = _nearestOffset(points, details.localPosition.dx);
            });
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[Color(0xFFFFFCF7), Color(0xFFF8F1F4)],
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
                child: Transform(
                  alignment: Alignment.centerLeft,
                  transform: Matrix4.identity()
                    ..translateByDouble(_offsetX, 0, 0, 1)
                    ..scaleByDouble(_scale, 1.0, 1.0, 1.0),
                  child: SizedBox(
                    height: height,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: HrChartPainter(
                        points: points,
                        tooltipPoint: _tooltip,
                      ),
                    ),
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
