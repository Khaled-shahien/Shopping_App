import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/firebase/firebase_db.dart';
import 'core/font_licenses.dart';
import 'core/storage/json_store.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'feature/authentication/cubit/logic.dart';
import 'feature/cart/cubit/cart_cubit.dart';
import 'feature/favorite_screen/cubit/favorites_cubit.dart';
import 'feature/home/cubit/tab_cubit.dart';
import 'feature/home/home.dart';
import 'feature/home_screen/cubit/product_cubit.dart';
import 'feature/home_screen/cubit/recent_cubit.dart';
import 'feature/onboarding_screen/onboarding_screen.dart';
import 'feature/orders/cubit/orders_cubit.dart';
import 'firebase_options.dart';

/// Set to use the Firebase emulators on this computer instead of the real
/// project: `--dart-define=USE_FIREBASE_EMULATOR=true`.
const _useEmulator = bool.fromEnvironment('USE_FIREBASE_EMULATOR');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  final (store, _) = await (
    JsonStore.open(),
    Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform),
  ).wait;
  if (_useEmulator) {
    const host = '10.0.2.2';
    FirebaseFirestore.instance.useFirestoreEmulator(host, 8080);
    await FirebaseAuth.instance.useAuthEmulator(host, 9099);
  }
  runApp(MyApp(database: FirebaseDataBase(), store: store));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.database, required this.store});

  /// Replaced by data in memory in the demo entry point and in tests.
  final FirebaseDataBase database;
  final JsonStore store;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit(store)),
        BlocProvider(create: (_) => TabCubit()),
        BlocProvider(create: (_) => UserCubit(database)),
        // At once, not when its page opens: the bag needs the products too.
        BlocProvider(create: (_) => ProductCubit(database), lazy: false),
        BlocProvider(
          create: (context) =>
              FavoritesCubit(database, store, context.read<UserCubit>()),
        ),
        BlocProvider(
          create: (context) =>
              CartCubit(database, store, context.read<UserCubit>()),
        ),
        BlocProvider(
          create: (context) => OrdersCubit(store, context.read<UserCubit>()),
          lazy: false,
        ),
        BlocProvider(
          create: (context) => RecentCubit(store, context.read<UserCubit>()),
          lazy: false,
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, mode) => MaterialApp(
          title: 'Shopping App',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(),
          darkTheme: buildAppTheme(Brightness.dark),
          themeMode: mode,
          home: _FirstPage(store: store),
        ),
      ),
    );
  }
}

/// Decides once. A later sign-out must not bring the introduction back over
/// an open app.
class _FirstPage extends StatefulWidget {
  const _FirstPage({required this.store});

  final JsonStore store;

  @override
  State<_FirstPage> createState() => _FirstPageState();
}

class _FirstPageState extends State<_FirstPage> {
  late final bool _introduce =
      !OnboardingScreen.wasSeen(widget.store) &&
      context.read<UserCubit>().state.user == null;

  @override
  Widget build(BuildContext context) =>
      _introduce ? OnboardingScreen(store: widget.store) : const Home();
}
