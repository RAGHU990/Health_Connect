import 'package:flutter/material.dart';

class HrChartPainter extends CustomPainter {
  HrChartPainter({
    required this.points,
    required this.tooltipPoint,
    required this.onPainted,
  });

  final List<Offset> points;
  final Offset? tooltipPoint;
  final ValueChanged<double> onPainted;

  final Paint _linePaint = Paint()
    ..color = const Color(0xFFE11D48)
    ..strokeWidth = 2
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  final Paint _fillPaint = Paint()..style = PaintingStyle.fill;
  final Paint _gridPaint = Paint()
    ..color = const Color(0x1F0F172A)
    ..strokeWidth = 1;
  final Paint _tooltipPaint = Paint()
    ..color = const Color(0xFFE11D48)
    ..style = PaintingStyle.fill;
  final Path _linePath = Path();
  final Path _fillPath = Path();

  @override
  void paint(Canvas canvas, Size size) {
    final Stopwatch stopwatch = Stopwatch()..start();
    if (points.isEmpty) {
      stopwatch.stop();
      onPainted(stopwatch.elapsedMicroseconds / 1000);
      return;
    }

    for (int i = 0; i <= 4; i++) {
      final double y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), _gridPaint);
    }

    _linePath
      ..reset()
      ..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      _linePath.lineTo(points[i].dx, points[i].dy);
    }

    _fillPaint.shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: <Color>[Color(0x55E11D48), Color(0x00E11D48)],
    ).createShader(Offset.zero & size);

    _fillPath
      ..reset()
      ..addPath(_linePath, Offset.zero)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();

    canvas.drawPath(_fillPath, _fillPaint);
    canvas.drawPath(_linePath, _linePaint);

    if (tooltipPoint != null) {
      canvas.drawCircle(tooltipPoint!, 5, _tooltipPaint);
    }

    stopwatch.stop();
    onPainted(stopwatch.elapsedMicroseconds / 1000);
  }

  @override
  bool shouldRepaint(covariant HrChartPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.tooltipPoint != tooltipPoint;
  }
}
