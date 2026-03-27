import 'package:flutter/material.dart';

class StepsChartPainter extends CustomPainter {
  StepsChartPainter({
    required this.points,
    required this.highlight,
    required this.onPainted,
  });

  final List<Offset> points;
  final Offset? highlight;
  final ValueChanged<double> onPainted;

  final Paint _linePaint = Paint()
    ..color = const Color(0xFF0F766E)
    ..strokeWidth = 2.5
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  final Paint _fillPaint = Paint()..style = PaintingStyle.fill;
  final Paint _gridPaint = Paint()
    ..color = const Color(0x1F0F172A)
    ..strokeWidth = 1;
  final Paint _dotPaint = Paint()
    ..color = const Color(0xFF0F766E)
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

    for (int i = 0; i <= 3; i++) {
      final double y = size.height * i / 3;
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
      colors: <Color>[Color(0x6614B8A6), Color(0x0014B8A6)],
    ).createShader(Offset.zero & size);

    _fillPath
      ..reset()
      ..addPath(_linePath, Offset.zero)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();

    canvas.drawPath(_fillPath, _fillPaint);
    canvas.drawPath(_linePath, _linePaint);

    if (highlight != null) {
      canvas.drawCircle(highlight!, 4, _dotPaint);
    }
    stopwatch.stop();
    onPainted(stopwatch.elapsedMicroseconds / 1000);
  }

  @override
  bool shouldRepaint(covariant StepsChartPainter oldDelegate) {
    return oldDelegate.points != points || oldDelegate.highlight != highlight;
  }
}
