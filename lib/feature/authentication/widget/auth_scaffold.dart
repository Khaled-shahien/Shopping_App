import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cart/cubit/cart_cubit.dart';
import '../../favorite_screen/cubit/favorites_cubit.dart';
import '../cubit/logic.dart';

/// Shared layout of the sign-in and sign-up pages.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.photo,
    required this.title,
    required this.children,
    this.error,
  });

  final String photo;
  final String title;
  final List<Widget> children;

  /// Why the last try failed.
  final String? error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final busy = context.select<UserCubit, bool>((users) => users.state.busy);
    final hasSomething =
        context.select<CartCubit, bool>((bag) => bag.state.isNotEmpty) ||
        context.select<FavoritesCubit, bool>((f) => f.state.isNotEmpty);
    return PopScope(
      // The answer is on its way: leaving now would hide it.
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(),
        body: SafeArea(
          top: false,
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Image.asset(
                          photo,
                          height: MediaQuery.sizeOf(context).height * 0.2,
                          fit: BoxFit.cover,
                          excludeFromSemantics: true,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: theme.textTheme.headlineMedium,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        hasSomething
                            ? 'Your bag and favorites on this phone come with '
                                  'you.'
                            : 'Your favorites and bag, on every phone you use.',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...children,
                      if (error != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Semantics(
                            liveRegion: true,
                            child: Text(
                              error!,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: theme.colorScheme.error,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Question? Action" row under the submit button.
class AuthSwitchRow extends StatelessWidget {
  const AuthSwitchRow({
    super.key,
    required this.question,
    required this.action,
    required this.onPressed,
  });

  final String question;
  final String action;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(question),
      TextButton(onPressed: onPressed, child: Text(action)),
    ],
  );
}
