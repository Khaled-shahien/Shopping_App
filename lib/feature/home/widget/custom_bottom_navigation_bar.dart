import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/formatters.dart';
import '../../cart/cubit/cart_cubit.dart';
import '../cubit/tab_cubit.dart';

/// The tab bar of the home screen, in the ink of the brand.
class CustomBottomNavigationBar extends StatelessWidget {
  const CustomBottomNavigationBar({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final count = context.select<CartCubit, int>((bag) => bag.count);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: NavigationBar(
        height: 68,
        backgroundColor: scheme.surfaceContainerLow,
        indicatorColor: scheme.primary,
        selectedIndex: context.watch<TabCubit>().state.index,
        onDestinationSelected: (index) =>
            context.read<TabCubit>().open(HomeTab.values[index]),
        destinations: [
          _tab(context, Icons.storefront_outlined, Icons.storefront, 'Shop'),
          _tab(context, Icons.favorite_border, Icons.favorite, 'Favorites'),
          _tab(
            context,
            Icons.shopping_bag_outlined,
            Icons.shopping_bag,
            'Bag',
            count: count,
          ),
          _tab(context, Icons.person_outline, Icons.person, 'Account'),
        ],
      ),
    );
  }

  NavigationDestination _tab(
    BuildContext context,
    IconData icon,
    IconData selectedIcon,
    String label, {
    int count = 0,
  }) {
    final scheme = Theme.of(context).colorScheme;
    Widget badge(Widget icon) => count == 0
        ? icon
        : Badge(
            backgroundColor: scheme.error,
            textColor: scheme.onError,
            label: Text(
              count > 99 ? '99+' : '$count',
              semanticsLabel: countOf(count, 'item'),
              textScaler: TextScaler.noScaling,
            ),
            child: icon,
          );
    return NavigationDestination(
      icon: badge(Icon(icon)),
      selectedIcon: badge(Icon(selectedIcon, color: scheme.onPrimary)),
      label: label,
    );
  }
}
