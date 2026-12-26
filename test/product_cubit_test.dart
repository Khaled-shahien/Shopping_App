import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_app/core/firebase/firebase_db.dart';
import 'package:shopping_app/core/storage/json_store.dart';
import 'package:shopping_app/core/theme/theme_cubit.dart';
import 'package:shopping_app/feature/authentication/cubit/logic.dart';
import 'package:shopping_app/feature/home_screen/cubit/product_cubit.dart';
import 'package:shopping_app/feature/home_screen/cubit/recent_cubit.dart';
import 'package:shopping_app/feature/home_screen/model/product_filter.dart';

import '../tool/memory_database.dart';
import 'helpers/builders.dart';

void main() {
  final catalog = [
    product('Casual T-Shirt', cents: 2999, description: 'Soft cotton.'),
    product('Denim Jacket', cents: 5999),
    product('Running Sneakers', cents: 7999, category: 'Shoes'),
    product('Smart Watch', cents: 19999, category: 'Watches'),
  ];

  late MemoryDatabase db;
  late ProductCubit cubit;

  List<String> names() => [for (final p in cubit.state.visible) p.name];

  setUp(() {
    db = MemoryDatabase(products: catalog);
    cubit = ProductCubit(db);
  });

  tearDown(() => cubit.close());

  group('the catalog', () {
    test('loads and then follows the shop', () async {
      final fresh = ProductCubit(db);
      addTearDown(fresh.close);
      expect(fresh.state.status, CatalogStatus.loading);
      await pumpEventQueue();
      expect(fresh.state.status, CatalogStatus.ready);
      expect(names(), hasLength(4));

      db.products = catalog.sublist(1);
      await pumpEventQueue();
      expect(names(), hasLength(3));
    });

    test('knows its categories, highest price and similar products', () async {
      db.products = [...catalog, product('Hat', category: 'Hats')];
      await pumpEventQueue();

      expect(cubit.state.categories, ['Clothes', 'Shoes', 'Watches', 'Hats']);
      expect(cubit.state.highestCents, 19999);
      expect(cubit.state.similarTo(catalog.first).map((p) => p.name), [
        'Denim Jacket',
      ]);
    });

    test('a failure says what to do, and trying again helps', () async {
      await cubit.close();
      db.error = FirebaseException(plugin: 'db', code: 'unavailable');
      cubit = ProductCubit(db);
      await pumpEventQueue();
      expect(cubit.state.status, CatalogStatus.failure);
      expect(cubit.state.error, contains('Check your internet'));

      db.error = null;
      expect(await cubit.refresh(), isTrue);
      expect(cubit.state.status, CatalogStatus.ready);
    });

    testWidgets('follows the shop again after an error', (tester) async {
      db.error = StateError('refused');
      final shop = ProductCubit(db);
      await tester.pump();
      expect(shop.state.status, CatalogStatus.failure);

      db.error = null;
      await tester.pump(retryAfter);
      await tester.pump();
      expect(shop.state.status, CatalogStatus.ready);
      await shop.close();
    });

    test('a failure keeps the products that are already there', () async {
      await pumpEventQueue();
      db.error = StateError('offline');
      expect(await cubit.refresh(), isFalse);

      expect(cubit.state.status, CatalogStatus.ready);
      expect(names(), hasLength(4));
    });

    testWidgets('says that it is offline only after a while', (tester) async {
      db.offline = true;
      final offline = ProductCubit(db);
      await tester.pump(const Duration(seconds: 1));
      expect(offline.state.status, CatalogStatus.ready);
      expect(offline.state.offline, isFalse);

      await tester.pump(ProductCubit.offlineAfter);
      expect(offline.state.offline, isTrue);

      db.goOnline();
      await tester.pump();
      expect(offline.state.offline, isFalse);
      await offline.close();
    });

    test('no copy and no connection is a failure, not an empty shop', () async {
      final empty = ProductCubit(MemoryDatabase()..offline = true);
      addTearDown(empty.close);
      await pumpEventQueue();

      expect(empty.state.status, CatalogStatus.failure);
    });

    test('closing during a refresh is safe', () async {
      await pumpEventQueue();
      final refresh = cubit.refresh();
      await cubit.close();
      await refresh;
    });
  });

  group('the filter', () {
    setUp(pumpEventQueue);

    test('finds words in the name, category and description', () {
      cubit.search('  sNEAK ');
      expect(names(), ['Running Sneakers']);
      cubit.search('cotton shirt');
      expect(names(), ['Casual T-Shirt']);
      cubit.search('watches');
      expect(names(), ['Smart Watch']);
      cubit.search('cotton watch');
      expect(names(), isEmpty);
    });

    test('combines category, search and price', () {
      cubit
        ..showCategory('Clothes')
        ..search('t');
      expect(names(), ['Casual T-Shirt', 'Denim Jacket']);

      cubit.show(cubit.state.filter.withPrice(3000, null));
      expect(names(), ['Denim Jacket']);

      cubit.clearFilters();
      expect(cubit.state.filter.isDefault, isTrue);
      expect(names(), hasLength(4));
    });

    test('includes the limits of the price', () {
      cubit.show(const ProductFilter(minCents: 5999, maxCents: 7999));
      expect(names(), ['Denim Jacket', 'Running Sneakers']);
    });

    test('sorts without changing the catalog', () {
      cubit.show(const ProductFilter(sort: ProductSort.priceDown));
      expect(names().first, 'Smart Watch');
      cubit.show(const ProductFilter(sort: ProductSort.priceUp));
      expect(names().first, 'Casual T-Shirt');
      cubit.show(const ProductFilter(sort: ProductSort.name));
      expect(names(), [
        'Casual T-Shirt',
        'Denim Jacket',
        'Running Sneakers',
        'Smart Watch',
      ]);
      expect(cubit.state.products, catalog);
    });

    test('stays when the catalog changes', () async {
      cubit.showCategory('Shoes');
      db.products = [...catalog, product('Boots', category: 'Shoes')];
      await pumpEventQueue();

      expect(names(), ['Running Sneakers', 'Boots']);
    });
  });

  group('on this phone', () {
    test('recently seen products are kept, newest first, without a double, '
        'until somebody signs out', () async {
      db.addAccount('sara@example.com');
      final store = MemoryStore();
      final users = UserCubit(db);
      final recent = RecentCubit(store, users);
      addTearDown(users.close);
      addTearDown(recent.close);
      for (final id in ['a', 'b', 'a', for (var i = 0; i < 20; i++) 'p$i']) {
        recent.see(id);
      }
      recent.see('a');

      final reopened = RecentCubit(store, users);
      addTearDown(reopened.close);
      expect(reopened.state.take(2), ['a', 'p19']);
      expect(reopened.state, hasLength(12));

      await users.signIn('sara@example.com', 'secret-1');
      await pumpEventQueue();
      expect(recent.state, hasLength(12));
      await users.signOut();
      await pumpEventQueue();
      expect(recent.state, isEmpty);
    });

    test('the theme is remembered, and damaged values mean "system"', () {
      final store = MemoryStore();
      ThemeCubit(store).choose(ThemeMode.dark);
      expect(ThemeCubit(store).state, ThemeMode.dark);

      store.values[ThemeCubit.storageKey] = '"purple"';
      expect(ThemeCubit(store).state, ThemeMode.system);
    });
  });
}
