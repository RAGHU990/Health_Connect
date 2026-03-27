import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:health_connect/presentation/widgets/charts/chart_painter_hr.dart';

void main() {
  testGoldens('HR chart renders deterministic dataset',
      (WidgetTester tester) async {
    final List<Offset> points = List<Offset>.generate(
      50,
      (int index) => Offset(index * 7.2, 150 - (index % 10) * 8),
    );

    await tester.pumpWidgetBuilder(
      Center(
        child: SizedBox(
          width: 360,
          height: 180,
          child: CustomPaint(
            painter: HrChartPainter(
              points: points,
              tooltipPoint: null,
              fillShader: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[Color(0x26B01030), Color(0x05FF9CAA)],
              ).createShader(const Rect.fromLTWH(0, 0, 360, 180)),
            ),
          ),
        ),
      ),
      surfaceSize: const Size(360, 180),
    );

    await screenMatchesGolden(tester, 'hr_chart_synthetic');
  });
}
