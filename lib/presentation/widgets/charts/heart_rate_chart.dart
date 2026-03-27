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
  static const EdgeInsets _plotPadding = EdgeInsets.fromLTRB(10, 10, 10, 12);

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
        final bool hasData = points.isNotEmpty;
        final Shader fillShader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0x26B01030), Color(0x05FF9CAA)],
        ).createShader(Offset.zero & size);

        return GestureDetector(
          onScaleStart: hasData
              ? (ScaleStartDetails details) {
                  _scaleStart = _scale;
                  _offsetXStart = _offsetX - details.localFocalPoint.dx;
                }
              : null,
          onScaleUpdate: hasData
              ? (ScaleUpdateDetails details) {
                  setState(() {
                    _scale = (_scaleStart * details.scale)
                        .clamp(1.0, 5.0)
                        .toDouble();
                    final double maxPan = size.width * (_scale - 1);
                    _offsetX = (details.localFocalPoint.dx + _offsetXStart)
                        .clamp(-maxPan, 0.0)
                        .toDouble();
                    _tooltip =
                        _nearestOffset(points, details.localFocalPoint.dx);
                  });
                }
              : null,
          onTapUp: hasData
              ? (TapUpDetails details) {
                  setState(() {
                    _tooltip = _nearestOffset(points, details.localPosition.dx);
                  });
                }
              : null,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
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
                child: hasData
                    ? Transform(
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
                              fillShader: fillShader,
                            ),
                          ),
                        ),
                      )
                    : const _EmptyHeartRateState(),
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

class _EmptyHeartRateState extends StatelessWidget {
  const _EmptyHeartRateState();

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFFFFEFE), Color(0xFFFFF7F8)],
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
                  color: const Color(0xFFFFE5E9),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.favorite_rounded,
                  color: Color(0xFFB0183C),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'No heart-rate samples yet',
                textAlign: TextAlign.center,
                style: textTheme.titleSmall?.copyWith(
                  color: const Color(0xFF191C1F),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Once Health Connect is ready, live pulse samples will render here automatically.',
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
