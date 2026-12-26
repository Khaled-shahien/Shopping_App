import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cart/cart_screen.dart';
import '../favorite_screen/favorite_screen.dart';
import '../home_screen/home_screen_product.dart';
import '../profile_screen/profile_screen.dart';
import 'cubit/tab_cubit.dart';
import 'widget/custom_bottom_navigation_bar.dart';

/// The four tabs of the app.
class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    final tab = context.watch<TabCubit>().state;
    return PopScope(
      // Back returns to the shop before it leaves the app.
      canPop: tab == HomeTab.shop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.read<TabCubit>().open(HomeTab.shop);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: Theme.of(context).appBarTheme.systemOverlayStyle!,
        child: Scaffold(
          bottomNavigationBar: const CustomBottomNavigationBar(),
          // Keeps the scroll position and filters of every tab.
          body: IndexedStack(
            index: tab.index,
            children: const [
              HomeScreenProduct(),
              FavoriteScreen(),
              CartScreen(),
              ProfileScreen(),
            ],
          ),
        ),
      ),
    );
  }
}
