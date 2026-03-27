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
    if (bugButton.evaluate().isNotEmpty) {
      await tester.tap(bugButton);
      await tester.pumpAndSettle();

      final Finder toggle = find.byKey(const Key('sim_toggle'));
      if (toggle.evaluate().isNotEmpty) {
        await tester.tap(toggle);
        await tester.pumpAndSettle();
      }

      await tester.pageBack();
      await tester.pumpAndSettle();
    }

    for (int i = 0; i < 20; i++) {
      await tester.pump(const Duration(seconds: 3));
    }

    expect(find.byKey(const Key('hud_build')), findsOneWidget);
    expect(find.byKey(const Key('hud_paint')), findsOneWidget);
    expect(find.byKey(const Key('hud_fps')), findsOneWidget);
  });
}
