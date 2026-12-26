import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/storage/json_store.dart';
import '../authentication/login_screen/login_screen.dart';
import '../home/home.dart';
import 'widget/custom_slider_image.dart';

/// The first page, shown once.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key, required this.store});

  static const storageKey = 'onboarding.seen';

  static bool wasSeen(JsonStore store) => store.read(storageKey) == true;

  final JsonStore store;

  void _enter(BuildContext context, {bool signIn = false}) {
    unawaited(store.write(storageKey, true));
    final navigator = Navigator.of(context);
    unawaited(
      navigator.pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const Home()),
      ),
    );
    if (signIn) {
      unawaited(
        navigator.push(
          MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final height = MediaQuery.sizeOf(context).height;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: theme.appBarTheme.systemOverlayStyle!,
      child: Scaffold(
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton(
                    onPressed: () => _enter(context),
                    child: const Text('Start shopping'),
                  ),
                  const SizedBox(height: 4),
                  TextButton(
                    onPressed: () => _enter(context, signIn: true),
                    child: const Text('I have an account'),
                  ),
                ],
              ),
            ),
          ),
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                children: [
                  SizedBox(
                    height: height * 0.45,
                    child: const CustomSliderImage(),
                  ),
                  const SizedBox(height: 28),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      'Find Your\nBest Style',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        fontSize: 40,
                        height: 1.1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      'Look around, keep what you love and fill your bag. '
                      'No account needed.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
