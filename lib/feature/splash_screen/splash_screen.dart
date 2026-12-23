import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping_app/core/routes/app_routes.dart';

import '../authentication/cubit/logic.dart';
import '../authentication/cubit/states.dart';
import '../home/home.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _controller.forward();

    _openNextScreen();
  }

  /// Shows the splash for at least two seconds while the saved session is
  /// restored, then opens the shop or the onboarding.
  Future<void> _openNextScreen() async {
    final cubit = context.read<UserCubit>();
    final (restored, _) = await (
      cubit.restoreSession().timeout(
        const Duration(seconds: 8),
        onTimeout: () => false,
      ),
      Future<void>.delayed(const Duration(seconds: 2)),
    ).wait;
    if (!mounted) return;

    final state = cubit.state;
    if (restored && state is UserSuccess) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(builder: (_) => Home(user: state.user)),
      );
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.onboarding);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/splashimg.jpg'),
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }
}
