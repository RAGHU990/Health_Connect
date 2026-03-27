import 'package:flutter/material.dart';

class StepsChartPainter extends CustomPainter {
  StepsChartPainter({
    required this.points,
    required this.highlight,
  });

  final List<Offset> points;
  final Offset? highlight;

  final Paint _linePaint = Paint()
    ..color = const Color(0xFF006A6A)
    ..strokeWidth = 3
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  final Paint _fillPaint = Paint()..style = PaintingStyle.fill;
  final Paint _gridPaint = Paint()
    ..color = const Color(0x14C1C7D0)
    ..strokeWidth = 1;
  final Paint _dotPaint = Paint()
    ..color = const Color(0xFF006A6A)
    ..style = PaintingStyle.fill;
  final Path _linePath = Path();
  final Path _fillPath = Path();

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) {
      return;
    }

    for (int i = 0; i <= 3; i++) {
      final double y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), _gridPaint);
    }

    if (points.length == 1) {
      canvas.drawCircle(points.first, 5, _dotPaint);
      return;
    }

    _buildSmoothPath(_linePath);

    _fillPaint.shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: <Color>[Color(0x26006A6A), Color(0x046FD7D6)],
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
  }

  void _buildSmoothPath(Path path) {
    path
      ..reset()
      ..moveTo(points.first.dx, points.first.dy);

    if (points.length == 1) {
      return;
    }

    for (int i = 1; i < points.length - 1; i++) {
      final double midX = (points[i].dx + points[i + 1].dx) / 2;
      final double midY = (points[i].dy + points[i + 1].dy) / 2;
      path.quadraticBezierTo(points[i].dx, points[i].dy, midX, midY);
    }

    path.quadraticBezierTo(
      points.last.dx,
      points.last.dy,
      points.last.dx,
      points.last.dy,
    );
  }

  @override
  bool shouldRepaint(covariant StepsChartPainter oldDelegate) {
    return oldDelegate.points != points || oldDelegate.highlight != highlight;
  }
}
