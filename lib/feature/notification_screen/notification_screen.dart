import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/formatters.dart';
import '../../core/widget/status_message.dart';
import '../order_details/order_details.dart';
import '../orders/cubit/orders_cubit.dart';

/// Updates about demo orders placed in this session.
class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrdersCubit>().state;
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Text(
              'Updates',
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: orders.isEmpty
                ? const StatusMessage(
                    icon: Icons.notifications_none,
                    title: 'No updates yet',
                    message: 'Orders you place will appear here.',
                  )
                : ListView.builder(
                    itemCount: orders.length,
                    itemBuilder: (context, index) {
                      final order = orders[index];
                      final items = order.count == 1 ? 'item' : 'items';
                      return ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.shopping_bag_outlined),
                        ),
                        title: Text('Order #${order.number} placed'),
                        subtitle: Text(
                          '${order.count} $items · ${formatPrice(order.total)}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => OrderDetailsScreen(order: order),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
