import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_pages.dart';
import 'helpers/launch_app.dart';

/// Every page with text at 200% on a small phone, and on a tablet.
void main() {
  for (final MapEntry(key: name, value: (prepare, go)) in appPages.entries) {
    testWidgets('$name has room for everything', (tester) async {
      for (final (size, scale) in [
        (const Size(320, 640), 2.0),
        (const Size(800, 1280), 1.0),
      ]) {
        final app = LaunchedApp();
        await prepare(app);
        await app.open(tester, size: size, textScale: scale);
        await go(tester);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('the introduction has room for everything', (tester) async {
    await LaunchedApp(introductionSeen: false)
        .open(tester, size: const Size(320, 640), textScale: 2);
    expect(tester.takeException(), isNull);
  });
}
