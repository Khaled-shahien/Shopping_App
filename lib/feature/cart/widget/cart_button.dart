import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widget/open_page.dart';
import '../cart_screen.dart';
import '../cubit/cart_cubit.dart';

/// Opens the bag and shows how many items are in it.
class CartButton extends StatelessWidget {
  const CartButton({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final count = context.select<CartCubit, int>((bag) => bag.count);
    return IconButton(
      tooltip: count == 0 ? 'Bag' : 'Bag, ${countOf(count, 'item')}',
      icon: Badge(
        isLabelVisible: count > 0,
        backgroundColor: scheme.error,
        textColor: scheme.onError,
        label: Text(
          count > 99 ? '99+' : '$count',
          textScaler: TextScaler.noScaling,
        ),
        child: const Icon(Icons.shopping_bag_outlined),
      ),
      onPressed: () => openPage<void>(context, const CartScreen()),
    );
  }
}
