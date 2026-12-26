import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_app/core/storage/json_store.dart';
import 'package:shopping_app/feature/home/cubit/tab_cubit.dart';
import 'package:shopping_app/main.dart';

import '../../tool/memory_database.dart';
import 'builders.dart';

final testCatalog = [
  product('Denim Jacket', cents: 5999),
  product('Sneakers', cents: 7999, category: 'Shoes'),
  product('Gold Watch', cents: 25000, category: 'Watches'),
  product('Plaid Shirt', cents: 4299),
];

/// The whole app on data in memory.
class LaunchedApp {
  LaunchedApp({bool introductionSeen = true}) {
    if (introductionSeen) store.values['onboarding.seen'] = 'true';
  }

  final db = MemoryDatabase(products: testCatalog)
    ..addAccount('sara@example.com');
  final store = MemoryStore();

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double textScale = 1,
    Brightness brightness = Brightness.light,
    bool settle = true,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    tester.platformDispatcher
      ..textScaleFactorTestValue = textScale
      ..platformBrightnessTestValue = brightness;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    // Ends an app that is already open, like closing it on the phone.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(MyApp(database: db, store: store));
    settle ? await tester.pumpAndSettle() : await tester.pump();
  }
}

Finder tab(String label) => find.widgetWithText(NavigationDestination, label);

extension AppActions on WidgetTester {
  Future<void> tapAndSettle(Finder finder) async {
    if (finder.evaluate().isEmpty) {
      // Further down in a list that builds only what shows.
      await scrollUntilVisible(
        finder,
        200,
        scrollable: find.byType(Scrollable).hitTestable().first,
      );
    }
    await ensureVisible(finder);
    await pumpAndSettle();
    await tap(finder);
    await pumpAndSettle();
  }

  Future<void> openTabNamed(HomeTab tab) async {
    element(find.byType(NavigationBar)).read<TabCubit>().open(tab);
    await pumpAndSettle();
  }

  /// Opens a product of the shop, which may be further down.
  Future<void> openProduct(String name) async {
    await scrollUntilVisible(
      find.text(name),
      200,
      scrollable: find
          .descendant(
            of: find.byKey(const PageStorageKey('shop')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tapAndSettle(find.text(name));
  }

  Future<void> signIn({
    String email = 'sara@example.com',
    String password = 'secret-1',
  }) async {
    await enterText(find.byType(TextFormField).first, email);
    await enterText(find.byType(TextFormField).last, password);
    await tapAndSettle(find.widgetWithText(FilledButton, 'Sign in'));
  }
}
