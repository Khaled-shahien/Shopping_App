import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_pages.dart';
import '../helpers/launch_app.dart';

/// Every page in both themes: colors, sizes of buttons and their labels.
void main() {
  Future<void> check(WidgetTester tester) async {
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  }

  for (final brightness in Brightness.values) {
    group(brightness.name, () {
      for (final MapEntry(key: name, value: (prepare, go))
          in appPages.entries) {
        testWidgets('$name can be read and used', (tester) async {
          final semantics = tester.ensureSemantics();
          final app = LaunchedApp();
          await prepare(app);
          await app.open(tester, brightness: brightness);
          await go(tester);
          await tester.pumpAndSettle();
          await check(tester);
          semantics.dispose();
        });
      }

      testWidgets('the introduction can be read and used', (tester) async {
        final semantics = tester.ensureSemantics();
        await LaunchedApp(introductionSeen: false)
            .open(tester, brightness: brightness);
        await check(tester);
        semantics.dispose();
      });
    });
  }
}
