import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:health_connect/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('HUD stays visible while dashboard updates',
      (WidgetTester tester) async {
    app.main();
    await tester.pumpAndSettle();

    final Finder bugButton = find.byIcon(Icons.bug_report_outlined);
    int initialUpdates = 0;
    if (bugButton.evaluate().isNotEmpty) {
      await tester.tap(bugButton);
      await tester.pumpAndSettle();

      final Finder updatesValue = find.byKey(const Key('debug_updates'));
      if (updatesValue.evaluate().isNotEmpty) {
        initialUpdates = _firstNumber(_plainText(tester, updatesValue)).round();
      }

      final Finder toggle = find.byKey(const Key('sim_toggle'));
      if (toggle.evaluate().isNotEmpty) {
        await tester.tap(toggle);
        await tester.pumpAndSettle();
      }

      final Finder injectDataset =
          find.widgetWithText(FilledButton, 'Inject Dataset');
      if (injectDataset.evaluate().isNotEmpty) {
        await tester.tap(injectDataset);
        await tester.pumpAndSettle();
      }

      await tester.pageBack();
      await tester.pumpAndSettle();
    }

    for (int i = 0; i < 20; i++) {
      await tester.pump(const Duration(seconds: 3));
    }

    final Finder buildFinder = find.byKey(const Key('hud_build'));
    final Finder paintFinder = find.byKey(const Key('hud_paint'));
    final Finder fpsFinder = find.byKey(const Key('hud_fps'));

    expect(buildFinder, findsOneWidget);
    expect(paintFinder, findsOneWidget);
    expect(fpsFinder, findsOneWidget);

    final double buildMs = _firstNumber(_plainText(tester, buildFinder));
    final double paintMs = _firstNumber(_plainText(tester, paintFinder));
    final double fps = _firstNumber(_plainText(tester, fpsFinder));

    expect(buildMs.isFinite, isTrue);
    expect(buildMs, greaterThanOrEqualTo(0));
    expect(paintMs, lessThanOrEqualTo(16.0));
    expect(fps, greaterThan(0));

    if (bugButton.evaluate().isNotEmpty) {
      await tester.tap(bugButton);
      await tester.pumpAndSettle();

      final Finder updatesValue = find.byKey(const Key('debug_updates'));
      expect(updatesValue, findsOneWidget);

      final int finalUpdates = _firstNumber(
        _plainText(tester, updatesValue),
      ).round();
      expect(finalUpdates, greaterThan(initialUpdates));
    }
  });
}

String _plainText(WidgetTester tester, Finder finder) {
  final Finder textFinder = find.descendant(
    of: finder,
    matching: find.byType(Text),
  );
  final Text text = tester.widget<Text>(textFinder.first);
  return text.data ?? text.textSpan?.toPlainText() ?? '';
}

double _firstNumber(String text) {
  final Match? match = RegExp(r'[\d.]+').firstMatch(text);
  return double.tryParse(match?.group(0) ?? '') ?? 0;
}
