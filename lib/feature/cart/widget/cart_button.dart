import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/color_manager/color_manager.dart';
import '../cart_screen.dart';
import '../cubit/cart_cubit.dart';

/// Opens the bag and shows how many items are in it.
class CartButton extends StatelessWidget {
  const CartButton({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.select<CartCubit, int>((c) => c.state.count);
    return IconButton(
      tooltip: count == 0 ? 'Shopping bag' : 'Shopping bag, $count items',
      style: IconButton.styleFrom(
        backgroundColor: ColorManager.secondaryColor,
        minimumSize: const Size.square(48),
      ),
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.shopping_bag_outlined),
      ),
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => const CartScreen()),
      ),
    );
  }
}
