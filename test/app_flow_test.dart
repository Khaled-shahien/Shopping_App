import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_app/feature/cart/cart_screen.dart';
import 'package:shopping_app/feature/home/cubit/tab_cubit.dart';
import 'package:shopping_app/feature/onboarding_screen/onboarding_screen.dart';
import 'package:shopping_app/feature/onboarding_screen/widget/custom_slider_image.dart';
import 'package:shopping_app/feature/show_product_details/photo_screen.dart';

import 'helpers/builders.dart';
import 'helpers/launch_app.dart';

void main() {
  group('the first start', () {
    testWidgets('shows the introduction once', (tester) async {
      final app = LaunchedApp(introductionSeen: false);
      await app.open(tester);
      expect(find.byType(OnboardingScreen), findsOneWidget);

      await tester.tapAndSettle(find.text('Start shopping'));
      expect(find.text('Find your best style'), findsOneWidget);

      await app.open(tester);
      expect(find.byType(OnboardingScreen), findsNothing);
      expect(find.text('4 pieces from \$42.99'), findsOneWidget);
    });

    testWidgets('leads to the sign-in and from there to the shop', (
      tester,
    ) async {
      await LaunchedApp(introductionSeen: false).open(tester);
      await tester.tapAndSettle(find.text('I have an account'));
      await tester.signIn();

      expect(find.text('You are signed in.'), findsOneWidget);
      expect(find.text('Find your best style'), findsOneWidget);
    });

    testWidgets('is skipped for somebody who is signed in', (tester) async {
      final app = LaunchedApp(introductionSeen: false);
      await app.db.signIn('sara@example.com', 'secret-1');
      app.db.offline = true;
      await app.open(tester);

      expect(find.text('Find your best style'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      expect(find.textContaining('No connection.'), findsOneWidget);
    });
  });

  testWidgets('somebody without an account buys, and finds everything again '
      'after a restart', (tester) async {
    final app = LaunchedApp();
    await app.open(tester);

    await tester.tapAndSettle(find.text('Sneakers'));
    await tester.tapAndSettle(find.text('Add to bag'));
    expect(find.text('Please choose a size first.'), findsOneWidget);
    expect(find.byTooltip('Bag'), findsOneWidget);

    await tester.tapAndSettle(find.text('42'));
    expect(find.text('Please choose a size first.'), findsNothing);
    await tester.tapAndSettle(find.text('Add to bag'));
    expect(find.text('Sneakers added to your bag'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Sneakers added to your bag'), findsNothing);

    await app.open(tester);
    expect(find.text('Seen recently'), findsOneWidget);
    await tester.tapAndSettle(tab('Bag'));
    expect(find.text('Size 42'), findsOneWidget);
    await tester.tapAndSettle(find.byTooltip('One more Sneakers'));
    expect(find.text(r'$159.98'), findsNWidgets(2));
    expect(find.text(r'$79.99 each'), findsOneWidget);

    await tester.tapAndSettle(find.text('Place demo order'));
    expect(find.text('Thank you! Your order is placed.'), findsOneWidget);
    expect(find.textContaining('nothing was charged'), findsOneWidget);
    await tester.tapAndSettle(find.text('Continue shopping'));
    expect(find.text('Find your best style'), findsOneWidget);

    await app.open(tester);
    await tester.openTabNamed(HomeTab.bag);
    expect(find.text('Your bag is empty'), findsOneWidget);
    await tester.openTabNamed(HomeTab.account);
    await tester.tapAndSettle(find.text('Orders'));
    await tester.tapAndSettle(find.text('Order #1'));
    await tester.tapAndSettle(find.text('Buy again'));
    await tester.tapAndSettle(find.text('View bag'));
    expect(find.text('Size 42'), findsOneWidget);
  });

  testWidgets('signing in keeps the bag, and signing out clears the phone', (
    tester,
  ) async {
    final app = LaunchedApp();
    await app.open(tester);
    await tester.tapAndSettle(find.byTooltip('Add Gold Watch to favorites'));
    await tester.tapAndSettle(find.text('Gold Watch'));
    await tester.tapAndSettle(find.text('Add to bag'));
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.openTabNamed(HomeTab.account);
    await tester.tapAndSettle(find.text('Sign in'));
    expect(find.textContaining('come with you'), findsOneWidget);
    await tester.signIn(password: 'wrong-1');
    expect(find.text('The email or password is incorrect.'), findsOneWidget);
    await tester.signIn();
    expect(find.text('sara@example.com'), findsOneWidget);
    expect(app.db.users['uid-1']!.bag, [line('gold-watch')]);
    expect(app.db.users['uid-1']!.favorites, {'gold-watch'});

    await tester.tapAndSettle(find.byTooltip('Change name'));
    await tester.enterText(find.byType(TextFormField), 'Sara Ali');
    await tester.tapAndSettle(find.text('Save'));
    expect(find.text('Sara Ali'), findsOneWidget);

    await tester.tapAndSettle(find.text('Sign out'));
    await tester.tapAndSettle(find.widgetWithText(TextButton, 'Sign out'));
    expect(find.text('Take your bag with you'), findsOneWidget);
    await tester.openTabNamed(HomeTab.bag);
    expect(find.text('Your bag is empty'), findsOneWidget);
    await tester.openTabNamed(HomeTab.favorites);
    expect(find.text('No favorites yet'), findsOneWidget);
  });

  testWidgets('two quick taps on the button are one request', (tester) async {
    final app = LaunchedApp();
    await app.open(tester);
    await tester.openTabNamed(HomeTab.account);
    await tester.tapAndSettle(find.text('Sign in'));
    await tester.enterText(
      find.byType(TextFormField).first,
      'sara@example.com',
    );
    await tester.enterText(find.byType(TextFormField).last, 'wrong-1');
    app.db.delay = const Duration(milliseconds: 300);
    final button = find.widgetWithText(FilledButton, 'Sign in');
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(app.db.calls, ['signIn']);
    expect(find.text('You are signed in.'), findsNothing);
    expect(find.text('The email or password is incorrect.'), findsOneWidget);
  });

  testWidgets('a full line of the bag says so', (tester) async {
    final app = LaunchedApp();
    app.store.values['guest.bag'] =
        '[{"productId":"gold-watch","quantity":10}]';
    await app.open(tester);
    await tester.openProduct('Gold Watch');
    await tester.tapAndSettle(find.text('Add to bag'));

    expect(find.text('Your bag cannot take more of this'), findsOneWidget);
  });

  testWidgets('a new account starts signed in', (tester) async {
    final app = LaunchedApp();
    await app.open(tester);
    await tester.openTabNamed(HomeTab.account);
    await tester.tapAndSettle(find.text('Create account'));
    await tester.tapAndSettle(
      find.widgetWithText(FilledButton, 'Create account'),
    );
    expect(find.text('Please enter your name'), findsOneWidget);
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Mona Ali');
    await tester.enterText(find.byType(TextFormField).at(1), 'mona@e.com');
    await tester.enterText(find.byType(TextFormField).at(2), 'secret-2');
    await tester.tapAndSettle(
      find.widgetWithText(FilledButton, 'Create account'),
    );
    expect(find.text('Mona Ali'), findsOneWidget);
    expect(find.text('MA'), findsOneWidget);
  });

  testWidgets('an account can be deleted with its password', (tester) async {
    final app = LaunchedApp();
    await app.db.signIn('sara@example.com', 'secret-1');
    // What the account did not get yet, as an earlier start left it.
    app.store.values['waiting.bag.uid-1'] =
        '[{"productId":"gold-watch","quantity":1}]';
    app.store.values['waiting.favorites.uid-1'] = '["gold-watch"]';
    app.db.error = StateError('refused');
    await app.open(tester);
    app.db
      ..error = null
      ..products = testCatalog;
    await tester.pumpAndSettle();
    await tester.openTabNamed(HomeTab.bag);
    await tester.tapAndSettle(find.text('Place demo order'));
    await tester.tapAndSettle(find.text('Continue shopping'));
    expect(app.store.values.keys, contains('orders.uid-1'));
    await tester.openTabNamed(HomeTab.account);

    await tester.tapAndSettle(find.text('Delete account'));
    await tester.enterText(find.byType(TextFormField), 'wrong-1');
    await tester.tapAndSettle(find.text('Delete account').last);
    expect(find.text('The email or password is incorrect.'), findsOneWidget);
    expect(app.db.users, isNotEmpty);

    await tester.enterText(find.byType(TextFormField), 'secret-1');
    await tester.tapAndSettle(find.text('Delete account').last);
    expect(find.text('Your account is deleted.'), findsOneWidget);
    expect(find.text('Take your bag with you'), findsOneWidget);
    expect(app.db.users, isEmpty);
    expect(app.store.values.keys, isNot(contains(contains('uid-1'))));
  });

  testWidgets('the introduction never replaces the open app', (tester) async {
    // Somebody who used version 1.0.0 is signed in and never saw it.
    final app = LaunchedApp(introductionSeen: false);
    await app.db.signIn('sara@example.com', 'secret-1');
    await app.open(tester);
    await tester.openTabNamed(HomeTab.account);
    await tester.tapAndSettle(find.text('Sign out'));
    await tester.tapAndSettle(find.text('Sign out').last);
    await tester.tapAndSettle(find.text('Appearance'));
    await tester.tapAndSettle(find.text('Dark'));

    expect(find.text('Start shopping'), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('buying again says when the bag is full', (tester) async {
    final app = LaunchedApp();
    app.store.values['guest.bag'] =
        '[{"productId":"gold-watch","quantity":10}]';
    await app.open(tester);
    await tester.openTabNamed(HomeTab.bag);
    await tester.tapAndSettle(find.text('Place demo order'));
    await tester.tapAndSettle(find.text('Continue shopping'));
    await tester.openTabNamed(HomeTab.account);
    await tester.tapAndSettle(find.text('Orders'));
    await tester.tapAndSettle(find.text('Order #1'));
    await tester.tapAndSettle(find.text('Buy again'));
    expect(find.text('Added to your bag'), findsOneWidget);

    await tester.tapAndSettle(find.text('Buy again'));
    expect(find.text('Added to your bag'), findsNothing);
    expect(find.text('Your bag cannot take more of this'), findsOneWidget);
  });

  testWidgets('a saved bag that is on its way is not an empty bag', (
    tester,
  ) async {
    final app = LaunchedApp();
    await app.db.signIn('sara@example.com', 'secret-1');
    app.db.documentsWait = true;
    await app.open(tester, settle: false);
    await tester.tap(tab('Bag'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Your bag is empty'), findsNothing);
    expect(find.text('Getting your bag'), findsOneWidget);
    await tester.tap(tab('Favorites'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('No favorites yet'), findsNothing);
    expect(find.text('Getting your favorites'), findsOneWidget);

    app.db.sendDocuments();
    await tester.pumpAndSettle();
    expect(find.text('No favorites yet'), findsOneWidget);
  });

  testWidgets('with assistive navigation only notices with a button stay', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(accessibleNavigation: true);
    final app = LaunchedApp();
    await app.open(tester);
    await tester.openTabNamed(HomeTab.account);
    await tester.tapAndSettle(find.text('Sign in'));
    await tester.signIn();
    expect(find.text('You are signed in.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    expect(find.text('You are signed in.'), findsNothing);

    await tester.openTabNamed(HomeTab.shop);
    await tester.openProduct('Gold Watch');
    await tester.tapAndSettle(find.text('Add to bag'));
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    expect(find.text('View bag'), findsOneWidget);
  });

  testWidgets('a favorite can be removed and brought back', (tester) async {
    await LaunchedApp().open(tester);
    await tester.tapAndSettle(find.byTooltip('Add Denim Jacket to favorites'));
    await tester.tapAndSettle(find.byTooltip('Add Sneakers to favorites'));
    await tester.tapAndSettle(tab('Favorites'));
    expect(find.text('Denim Jacket'), findsOneWidget);
    expect(find.text('Gold Watch'), findsNothing);

    await tester.tapAndSettle(find.widgetWithText(ChoiceChip, 'Shoes'));
    expect(find.text('Denim Jacket'), findsNothing);
    await tester.tapAndSettle(find.byTooltip('Remove Sneakers from favorites'));
    expect(find.text('Sneakers'), findsNothing);
    expect(find.text('Denim Jacket'), findsOneWidget);

    await tester.tapAndSettle(find.text('Undo'));
    expect(find.text('Sneakers'), findsOneWidget);
  });

  testWidgets('a bag line can be removed, brought back and moved', (
    tester,
  ) async {
    final app = LaunchedApp();
    app.store.values['guest.bag'] =
        '[{"productId":"denim-jacket","size":"M","quantity":2},'
        '{"productId":"gone","quantity":1}]';
    await app.open(tester);
    await tester.tapAndSettle(tab('Bag'));
    expect(find.text('No longer in the shop'), findsOneWidget);
    expect(find.text(r'$119.98'), findsNWidgets(2));

    await tester.tapAndSettle(find.byTooltip('Remove the product'));
    expect(find.text('No longer in the shop'), findsNothing);

    await tester.tapAndSettle(find.byTooltip('One less Denim Jacket'));
    await tester.tapAndSettle(find.byTooltip('Remove Denim Jacket'));
    expect(find.text('Your bag is empty'), findsOneWidget);
    await tester.tapAndSettle(find.text('Undo'));
    expect(find.text('Size M'), findsOneWidget);

    await tester.tapAndSettle(find.byTooltip('Move Denim Jacket to favorites'));
    expect(find.text('Your bag is empty'), findsOneWidget);
    await tester.tapAndSettle(tab('Favorites'));
    expect(find.text('Denim Jacket'), findsOneWidget);
    await tester.tapAndSettle(find.text('Undo'));
    expect(find.text('No favorites yet'), findsOneWidget);
    await tester.tapAndSettle(tab('Bag'));
    expect(find.text('Size M'), findsOneWidget);
  });

  testWidgets('the last size is chosen the next time, and says so', (
    tester,
  ) async {
    await LaunchedApp().open(tester);
    await tester.tapAndSettle(find.text('Denim Jacket'));
    await tester.tapAndSettle(find.text('L'));
    await tester.tapAndSettle(find.text('Add to bag'));
    // From "You may also like" to the other product.
    await tester.tapAndSettle(find.text('Plaid Shirt'));
    expect(find.text('Size: L, like last time'), findsOneWidget);
  });

  testWidgets('the photo opens on the whole screen', (tester) async {
    await LaunchedApp().open(tester);
    await tester.tapAndSettle(find.text('Gold Watch'));
    await tester.tapAndSettle(
      find.bySemanticsLabel('Photo of Gold Watch, opens full screen'),
    );
    expect(find.byType(PhotoScreen), findsOneWidget);
    await tester.tapAndSettle(find.byType(CloseButton));
    expect(find.byType(PhotoScreen), findsNothing);
  });

  group('looking for something', () {
    testWidgets('a search that finds nothing can be cleared', (tester) async {
      await LaunchedApp().open(tester);
      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('No product matches "zzz".'), findsOneWidget);

      await tester.tapAndSettle(find.text('Show everything'));
      expect(find.text('Denim Jacket'), findsOneWidget);
      expect(find.text('zzz'), findsNothing);
    });

    testWidgets('a category and a sheet with order and price', (tester) async {
      await LaunchedApp().open(tester);
      await tester.tapAndSettle(find.text('Clothes'));
      expect(find.text('2 products'), findsOneWidget);
      expect(find.text('Sneakers'), findsNothing);

      await tester.tapAndSettle(find.byTooltip('Sort and price'));
      expect(find.text(r'Price: $0 to $250'), findsOneWidget);
      await tester.tapAndSettle(find.text('Price: low to high'));
      await tester.tapAndSettle(find.text('Show 2 products'));
      expect(
        tester.getTopLeft(find.text('Plaid Shirt')).dx,
        lessThan(tester.getTopLeft(find.text('Denim Jacket')).dx),
      );

      await tester.tapAndSettle(find.byTooltip('Sort and price, in use'));
      await tester.tapAndSettle(find.text('Reset'));
      expect(find.byTooltip('Sort and price'), findsOneWidget);
      expect(find.text('2 products'), findsOneWidget);
    });
  });

  testWidgets('without products there is a way to try again', (tester) async {
    final app = LaunchedApp();
    app.db.error = FirebaseException(plugin: 'db', code: 'unavailable');
    await app.open(tester);
    expect(find.textContaining('Check your internet'), findsOneWidget);

    app.db.error = null;
    await tester.tapAndSettle(find.text('Try again'));
    expect(find.text('Denim Jacket'), findsOneWidget);
  });

  testWidgets('a change that the account refuses is taken back', (
    tester,
  ) async {
    final app = LaunchedApp();
    await app.db.signIn('sara@example.com', 'secret-1');
    await app.open(tester);
    app.db.error = StateError('refused');
    await tester.tapAndSettle(find.byTooltip('Add Denim Jacket to favorites'));

    expect(find.text('Could not update your favorites.'), findsOneWidget);
    expect(find.byTooltip('Add Denim Jacket to favorites'), findsOneWidget);
  });

  testWidgets('Back returns to the shop before it leaves the app', (
    tester,
  ) async {
    await LaunchedApp().open(tester);
    await tester.tapAndSettle(tab('Bag'));
    expect(find.text('Your bag is empty'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(CartScreen), findsNothing);
    expect(find.text('Find your best style'), findsOneWidget);
  });

  testWidgets('the theme can be chosen and is remembered', (tester) async {
    final app = LaunchedApp();
    await app.open(tester);
    await tester.openTabNamed(HomeTab.account);
    await tester.tapAndSettle(find.text('Appearance'));
    await tester.tapAndSettle(find.text('Dark'));
    Brightness brightness() =>
        Theme.of(tester.element(find.byType(NavigationBar))).brightness;
    expect(brightness(), Brightness.dark);

    await app.open(tester);
    expect(brightness(), Brightness.dark);
  });

  testWidgets('the carousel goes on past the last photo', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: CustomSliderImage())),
    );
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(seconds: 4));
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump();
    }
    final controller = tester
        .widget<PageView>(find.byType(PageView))
        .controller!;

    expect(controller.page!.round(), inInclusiveRange(1, 3));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
