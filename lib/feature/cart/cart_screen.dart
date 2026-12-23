import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/formatters.dart';
import '../../core/widget/button_1.dart';
import '../../core/widget/status_message.dart';
import '../order_details/order_details.dart';
import '../orders/cubit/orders_cubit.dart';
import 'cubit/cart_cubit.dart';
import 'widget/cart_line.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  void _placeOrder(BuildContext context) {
    final cart = context.read<CartCubit>();
    if (cart.state.isEmpty) return;
    final order = context.read<OrdersCubit>().place(cart.state.items);
    cart.clear();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(builder: (_) => OrderDetailsScreen(order: order)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartCubit>().state;
    return Scaffold(
      appBar: AppBar(title: const Text('Shopping bag')),
      body: cart.isEmpty
          ? StatusMessage(
              icon: Icons.shopping_bag_outlined,
              title: 'Your bag is empty',
              message: 'Add something you like and it will show up here.',
              actionLabel: 'Continue shopping',
              onAction: () => Navigator.pop(context),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final item in cart.items)
                  CartLine(key: ValueKey(item.key), item: item),
              ],
            ),
      bottomNavigationBar: cart.isEmpty
          ? null
          : SafeArea(
              minimum: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total'),
                      Text(
                        formatPrice(cart.total),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Button1(
                    text: 'Place demo order',
                    onTab: () => _placeOrder(context),
                  ),
                ],
              ),
            ),
    );
  }
}
