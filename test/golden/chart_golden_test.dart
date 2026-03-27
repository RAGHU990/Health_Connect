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
              onPainted: (_) {},
            ),
          ),
        ),
      ),
      surfaceSize: const Size(360, 180),
    );

    await screenMatchesGolden(tester, 'hr_chart_synthetic');
  });
}
