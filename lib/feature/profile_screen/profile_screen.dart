import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/theme_cubit.dart';
import '../../core/widget/mascot.dart';
import '../../core/widget/open_page.dart';
import '../../core/widget/page_body.dart';
import '../../core/widget/user_avatar.dart';
import '../authentication/cubit/logic.dart';
import '../authentication/login_screen/login_screen.dart';
import '../authentication/models/user_model.dart';
import '../authentication/signup_screen/signup_screen.dart';
import '../orders/cubit/orders_cubit.dart';
import '../orders/orders_screen.dart';
import 'widget/account_dialogs.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final users = context.read<UserCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'Your favorites, bag and orders are here again when you sign in on '
          'this phone. Orders are on this phone only.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (!(confirmed ?? false)) return;
    showNotice(messenger, await users.signOut() ?? 'You are signed out.');
  }

  @override
  Widget build(BuildContext context) {
    final account = context.watch<UserCubit>().state;
    final user = account.user;
    final orders = context.watch<OrdersCubit>().state.length;
    final theme = context.watch<ThemeCubit>().state;
    final margin = pageMargin(context, maxWidth: 640);

    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(margin, 8, margin, 24),
        children: [
          if (user == null) const _NoAccount() else _Header(user: user),
          const SizedBox(height: 24),
          ListTile(
            leading: const Icon(Icons.receipt_long_outlined),
            title: const Text('Orders'),
            subtitle: const Text('Demo orders on this phone'),
            trailing: orders == 0
                ? const Icon(Icons.chevron_right)
                : Text(
                    '$orders',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
            onTap: () => openPage<void>(context, const OrdersScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.brightness_6_outlined),
            title: const Text('Appearance'),
            subtitle: Text(themeLabel(theme)),
            onTap: () => showModalBottomSheet<void>(
              context: context,
              useSafeArea: true,
              isScrollControlled: true,
              builder: (_) => const _ThemeSheet(),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('Licenses'),
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'Shopping App',
              applicationIcon: const Padding(
                padding: EdgeInsets.all(12),
                child: Mascot(size: 72),
              ),
            ),
          ),
          if (user != null) ...[
            const Divider(height: 24),
            ListTile(
              enabled: !account.busy,
              leading: const Icon(Icons.logout),
              title: const Text('Sign out'),
              onTap: () => _signOut(context),
            ),
            ListTile(
              enabled: !account.busy,
              leading: const Icon(Icons.delete_outline),
              title: const Text('Delete account'),
              onTap: () => showDialog<void>(
                context: context,
                builder: (_) => DeleteAccountDialog(user: user),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        UserAvatar(name: user.name, radius: 32),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.name.isEmpty ? 'Your account' : user.name,
                style: theme.textTheme.headlineSmall,
              ),
              Text(
                user.email,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Change name',
          icon: const Icon(Icons.edit_outlined),
          onPressed: () => showDialog<void>(
            context: context,
            builder: (_) => ChangeNameDialog(name: user.name),
          ),
        ),
      ],
    );
  }
}

class _NoAccount extends StatelessWidget {
  const _NoAccount();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Mascot(size: 88),
            const SizedBox(height: 16),
            Text(
              'Take your bag with you',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'With an account, your favorites and bag are on every phone you '
              'use. You can shop without one.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => openPage<void>(context, const SignupScreen()),
                child: const Text('Create account'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => openPage<void>(context, const LoginScreen()),
                child: const Text('Sign in'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String themeLabel(ThemeMode mode) => switch (mode) {
  ThemeMode.system => 'Like the phone',
  ThemeMode.light => 'Light',
  ThemeMode.dark => 'Dark',
};

class _ThemeSheet extends StatelessWidget {
  const _ThemeSheet();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: RadioGroup<ThemeMode>(
        groupValue: context.watch<ThemeCubit>().state,
        onChanged: (mode) {
          if (mode != null) context.read<ThemeCubit>().choose(mode);
          unawaited(Navigator.maybePop(context));
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final mode in ThemeMode.values)
              RadioListTile<ThemeMode>(
                value: mode,
                title: Text(themeLabel(mode)),
              ),
          ],
        ),
      ),
    );
  }
}
