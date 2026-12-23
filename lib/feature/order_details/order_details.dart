import 'package:flutter/material.dart';

import '../../core/utils/formatters.dart';
import '../cart/widget/cart_line.dart';
import '../orders/model/order_model.dart';

/// Summary of a demonstration order.
class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({super.key, required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final placed = MaterialLocalizations.of(
      context,
    ).formatMediumDate(order.placedAt);

    return Scaffold(
      appBar: AppBar(title: const Text('Order details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Icon(Icons.check_circle_outline, size: 56),
          const SizedBox(height: 12),
          Text(
            'Order #${order.number} placed',
            textAlign: TextAlign.center,
            style: textTheme.titleLarge,
          ),
          Text(placed, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'This is a demo. Nothing was charged and nothing will be '
                    'delivered.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('Items', style: textTheme.titleMedium),
          const SizedBox(height: 10),
          for (final item in order.items) CartLine(item: item, editable: false),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total', style: textTheme.titleMedium),
              Text(formatPrice(order.total), style: textTheme.titleLarge),
            ],
          ),
        ],
      ),
    );
  }
}
