import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/routes/app_routes.dart';
import '../authentication/cubit/logic.dart';
import '../authentication/cubit/states.dart';
import '../authentication/models/user_model.dart';
import '../cart/cubit/cart_cubit.dart';
import '../favorite_screen/cubit/favorites_cubit.dart';
import '../favorite_screen/favorite_screen.dart';
import '../home_screen/home_screen_product.dart';
import '../notification_screen/notification_screen.dart';
import '../orders/cubit/orders_cubit.dart';
import '../profile_screen/profile_screen.dart';
import 'widget/custom_bottom_navigation_bar.dart';

/// Bottom-navigation shell for a signed-in [user].
class Home extends StatefulWidget {
  final UserModel user;
  const Home({super.key, required this.user});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    context.read<FavoritesCubit>().load(widget.user);
  }

  void _onUserState(BuildContext context, UserState state) {
    if (state is UserLoggedOut) {
      // The next account must not see this one's data.
      context.read<FavoritesCubit>().clear();
      context.read<CartCubit>().clear();
      context.read<OrdersCubit>().clear();
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
    } else if (state is UserError) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(state.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UserCubit, UserState>(
      listener: _onUserState,
      child: Scaffold(
        bottomNavigationBar: CustomBottomNavigationBar(
          currentIndex: _currentIndex,
          onTabChange: (index) => setState(() => _currentIndex = index),
        ),
        // Keeps each tab's scroll position and filters.
        body: IndexedStack(
          index: _currentIndex,
          children: [
            HomeScreenProduct(name: widget.user.name),
            const FavoriteScreen(),
            const NotificationScreen(),
            ProfileScreen(user: widget.user),
          ],
        ),
      ),
    );
  }
}
