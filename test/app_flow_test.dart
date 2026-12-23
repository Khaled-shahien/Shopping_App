import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_app/core/routes/app_routes.dart';
import 'package:shopping_app/core/theme/app_theme.dart';
import 'package:shopping_app/feature/authentication/cubit/logic.dart';
import 'package:shopping_app/feature/authentication/login_screen/login_screen.dart';
import 'package:shopping_app/feature/authentication/signup_screen/signup_screen.dart';
import 'package:shopping_app/feature/cart/cubit/cart_cubit.dart';
import 'package:shopping_app/feature/favorite_screen/cubit/favorites_cubit.dart';
import 'package:shopping_app/feature/home_screen/cubit/product_cubit.dart';
import 'package:shopping_app/feature/onboarding_screen/widget/custom_slider_image.dart';
import 'package:shopping_app/feature/orders/cubit/orders_cubit.dart';

import 'helpers/fake_firebase_database.dart';

void main() {
  late FakeFirebaseDataBase db;

  setUp(() async {
    db = FakeFirebaseDataBase(
      products: [
        product('Denim Jacket', price: 59.99),
        product('Sneakers', price: 79.99, category: 'Shoes'),
        product('Gold Watch', price: 250, category: 'Watches'),
      ],
    );
    await db.signUp(
      name: 'Sara',
      email: 'sara@example.com',
      password: 'secret-1',
    );
  });

  Future<void> pumpApp(WidgetTester tester, {double textScale = 1}) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => UserCubit(db)),
          BlocProvider(create: (_) => ProductCubit(firebaseDataBase: db)),
          BlocProvider(create: (_) => FavoritesCubit(db)),
          BlocProvider(create: (_) => CartCubit()),
          BlocProvider(create: (_) => OrdersCubit()),
        ],
        child: MaterialApp(
          theme: buildAppTheme(),
          home: const LoginScreen(),
          routes: {
            AppRoutes.login: (_) => const LoginScreen(),
            AppRoutes.signup: (_) => const SignupScreen(),
          },
        ),
      ),
    );
  }

  Future<void> signIn(
    WidgetTester tester, {
    String password = 'secret-1',
  }) async {
    await tester.enterText(
      find.byType(TextFormField).first,
      'sara@example.com',
    );
    await tester.enterText(find.byType(TextFormField).last, password);
    await tester.ensureVisible(find.text('Login'));
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
  }

  testWidgets('login validates the form', (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byType(TextFormField).first, 'not-an-email');
    await tester.ensureVisible(find.text('Login'));
    await tester.tap(find.text('Login'));
    await tester.pump();

    expect(find.text('Please enter a valid email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
  });

  testWidgets('a wrong password shows a message', (tester) async {
    await pumpApp(tester);
    await signIn(tester, password: 'wrong-1');

    expect(find.text('The email or password is incorrect.'), findsOneWidget);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('a favorite from the grid appears in the favorites tab', (
    tester,
  ) async {
    await pumpApp(tester);
    await signIn(tester);

    await tester.tap(find.byTooltip('Add Denim Jacket to favorites'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(NavigationDestination, 'Favorites'));
    await tester.pumpAndSettle();

    expect(find.text('Denim Jacket'), findsOneWidget);
    expect(find.text('Sneakers'), findsNothing);
  });

  testWidgets('bag, demo order, updates and sign out', (tester) async {
    await pumpApp(tester);
    await signIn(tester);

    await tester.tap(find.text('Sneakers'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('42'));
    await tester.tap(find.text('Add to bag'));
    await tester.pumpAndSettle();
    expect(find.text('Sneakers added to your bag'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Sneakers added to your bag'), findsNothing);
    await tester.tap(find.byTooltip('Shopping bag, 1 items'));
    await tester.pumpAndSettle();
    expect(find.text('Size: 42'), findsOneWidget);

    await tester.tap(find.byTooltip('Increase quantity'));
    await tester.pump();
    expect(find.text(r'$159.98'), findsNWidgets(2));

    await tester.tap(find.text('Place demo order'));
    await tester.pumpAndSettle();
    expect(find.text('Order #1 placed'), findsOneWidget);
    expect(find.textContaining('Nothing was charged'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(NavigationDestination, 'Updates'));
    await tester.pumpAndSettle();
    expect(find.text('Order #1 placed'), findsOneWidget);

    await tester.tap(find.widgetWithText(NavigationDestination, 'Profile'));
    await tester.pumpAndSettle();
    expect(find.text('sara@example.com'), findsOneWidget);
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('a failed catalog can be retried', (tester) async {
    await pumpApp(tester);
    final cubit = tester.element(find.byType(LoginScreen)).read<ProductCubit>();
    await signIn(tester);

    db.error = FirebaseException(plugin: 'firestore', code: 'unavailable');
    await cubit.getProducts();
    await tester.pumpAndSettle();
    expect(find.textContaining('Check your internet'), findsOneWidget);

    db.error = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Denim Jacket'), findsOneWidget);
  });

  testWidgets('an empty search can be cleared', (tester) async {
    await pumpApp(tester);
    await signIn(tester);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No products found'), findsOneWidget);

    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('Denim Jacket'), findsOneWidget);
    expect(find.text('zzz'), findsNothing);
  });

  testWidgets('the default price filter keeps the dearest product', (
    tester,
  ) async {
    await pumpApp(tester);
    await signIn(tester);

    await tester.tap(find.byTooltip('Filter products'));
    await tester.pumpAndSettle();
    expect(find.text(r'Max price: $250'), findsOneWidget);
    await tester.tap(find.text('Apply filters'));
    await tester.pumpAndSettle();

    expect(find.text('Gold Watch'), findsOneWidget);
  });

  testWidgets('main screens fit at double text size', (tester) async {
    await pumpApp(tester, textScale: 2);
    await signIn(tester);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Shopping bag'));
    await tester.pumpAndSettle();
    expect(find.text('Your bag is empty'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the onboarding carousel loops past the last photo', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: CustomSliderImage())),
    );
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(seconds: 3));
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
