import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_app/feature/home/cubit/tab_cubit.dart';

import 'builders.dart';
import 'launch_app.dart';

/// Sets up data before the app opens.
typedef Prepare = Future<void> Function(LaunchedApp app);

/// Goes from the shop to the page.
typedef Go = Future<void> Function(WidgetTester tester);

Future<void> _nothing(Object _) async {}

Future<void> _signedIn(LaunchedApp app) async {
  final user = app.db.users.values.first;
  await app.db.changeName(user.id, 'Sara With A Rather Long Family Name');
  await app.db.addFavorites(user.id, ['sneakers', 'gold-watch']);
  await app.db.changeBag(user.id, {
    for (final item in [
      line('denim-jacket', size: 'M', quantity: 10),
      line('gold-watch'),
      line('gone'),
    ])
      item.key: item,
  });
  await app.db.signIn('sara@example.com', 'secret-1');
}

Go _tab(HomeTab tab, [Go then = _nothing]) => (tester) async {
  await tester.openTabNamed(tab);
  await then(tester);
};

Go _tap(Finder Function() finder) =>
    (tester) => tester.tapAndSettle(finder());

/// Every page and sheet, in the state that shows most.
final appPages = <String, (Prepare, Go)>{
  'shop': (
    (app) async => app.store.values['recentlySeen'] = '["sneakers"]',
    _nothing,
  ),
  'shop without a connection': (
    (app) async => app.db.offline = true,
    (tester) => tester.pump(const Duration(seconds: 5)),
  ),
  'shop that did not load': (
    (app) async =>
        app.db.error = FirebaseException(plugin: 'db', code: 'unavailable'),
    _nothing,
  ),
  'search': (_nothing, (tester) => tester.enterText(_search, 'a')),
  'search without a result': (
    _nothing,
    (tester) => tester.enterText(_search, 'zzz'),
  ),
  'sort and price': (_nothing, _tap(() => find.byTooltip('Sort and price'))),
  'product': (_signedIn, (tester) => tester.openProduct('Denim Jacket')),
  'product without a size': (
    _nothing,
    (tester) async {
      await tester.openProduct('Denim Jacket');
      await tester.tapAndSettle(find.text('Add to bag'));
    },
  ),
  'favorites': (_signedIn, _tab(HomeTab.favorites)),
  'no favorites': (_nothing, _tab(HomeTab.favorites)),
  'bag': (_signedIn, _tab(HomeTab.bag)),
  'empty bag': (_nothing, _tab(HomeTab.bag)),
  'new order': (
    _signedIn,
    _tab(HomeTab.bag, _tap(() => find.text('Place demo order'))),
  ),
  'orders': (
    _signedIn,
    (tester) async {
      await tester.openTabNamed(HomeTab.bag);
      await tester.tapAndSettle(find.text('Place demo order'));
      await tester.tapAndSettle(find.text('Continue shopping'));
      await tester.openTabNamed(HomeTab.account);
      await tester.tapAndSettle(find.text('Orders'));
    },
  ),
  'account': (_signedIn, _tab(HomeTab.account)),
  'account, signed out': (_nothing, _tab(HomeTab.account)),
  'appearance': (
    _nothing,
    _tab(HomeTab.account, _tap(() => find.text('Appearance'))),
  ),
  'change name': (
    _signedIn,
    _tab(HomeTab.account, _tap(() => find.byTooltip('Change name'))),
  ),
  'delete account': (
    _signedIn,
    _tab(HomeTab.account, _tap(() => find.text('Delete account'))),
  ),
  'sign in': (
    _nothing,
    _tab(HomeTab.account, _tap(() => find.text('Sign in'))),
  ),
  'sign up': (
    _nothing,
    _tab(HomeTab.account, (tester) async {
      final button = find.widgetWithText(FilledButton, 'Create account');
      await tester.tapAndSettle(button);
      // With every message of the form.
      await tester.tapAndSettle(button);
    }),
  ),
};

final _search = find.byType(TextField);
