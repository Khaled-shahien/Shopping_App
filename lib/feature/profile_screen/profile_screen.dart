import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../authentication/cubit/logic.dart';
import '../authentication/cubit/states.dart';
import '../authentication/models/user_model.dart';
import '../favorite_screen/cubit/favorites_cubit.dart';
import '../orders/cubit/orders_cubit.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.user});

  final UserModel user;

  Future<void> _confirmSignOut(BuildContext context) async {
    final cubit = context.read<UserCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('Your bag and demo orders will be cleared.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await cubit.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final favorites = context.watch<FavoritesCubit>().state.length;
    final orders = context.watch<OrdersCubit>().state.length;
    final busy = context.watch<UserCubit>().state is UserLoading;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 12),
          const CircleAvatar(
            radius: 44,
            backgroundImage: AssetImage('assets/user.png'),
          ),
          const SizedBox(height: 16),
          Text(
            user.name.isEmpty ? 'Your account' : user.name,
            textAlign: TextAlign.center,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            user.email,
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge?.copyWith(color: Colors.grey.shade700),
          ),
          const SizedBox(height: 28),
          ListTile(
            leading: const Icon(Icons.favorite_border),
            title: const Text('Favorites'),
            trailing: Text('$favorites', style: textTheme.titleMedium),
          ),
          ListTile(
            leading: const Icon(Icons.receipt_long_outlined),
            title: const Text('Demo orders this session'),
            trailing: Text('$orders', style: textTheme.titleMedium),
          ),
          const Divider(height: 32),
          ListTile(
            enabled: !busy,
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () => _confirmSignOut(context),
          ),
        ],
      ),
    );
  }
}
