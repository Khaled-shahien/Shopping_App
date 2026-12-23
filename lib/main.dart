import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/firebase/firebase_db.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'feature/authentication/cubit/logic.dart';
import 'feature/authentication/login_screen/login_screen.dart';
import 'feature/authentication/signup_screen/signup_screen.dart';
import 'feature/cart/cubit/cart_cubit.dart';
import 'feature/favorite_screen/cubit/favorites_cubit.dart';
import 'feature/home_screen/cubit/product_cubit.dart';
import 'feature/orders/cubit/orders_cubit.dart';
import 'feature/onboarding_screen/onboarding_screen.dart';
import 'feature/splash_screen/splash_screen.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.database});

  /// Replaces Firebase, for the demo entry point and tests.
  final FirebaseDataBase? database;

  @override
  Widget build(BuildContext context) {
    final db = database ?? FirebaseDataBase();
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => UserCubit(db)),
        BlocProvider(create: (_) => ProductCubit(firebaseDataBase: db)),
        BlocProvider(create: (_) => FavoritesCubit(db)),
        BlocProvider(create: (_) => CartCubit()),
        BlocProvider(create: (_) => OrdersCubit()),
      ],
      child: MaterialApp(
        title: 'Shopping App',
        theme: buildAppTheme(),
        initialRoute: AppRoutes.splash,
        routes: {
          AppRoutes.splash: (_) => const SplashScreen(),
          AppRoutes.onboarding: (_) => const OnboardingScreen(),
          AppRoutes.login: (_) => const LoginScreen(),
          AppRoutes.signup: (_) => const SignupScreen(),
        },
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
