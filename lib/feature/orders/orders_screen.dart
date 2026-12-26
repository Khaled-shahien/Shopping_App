import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/formatters.dart';
import '../../core/widget/open_page.dart';
import '../../core/widget/page_body.dart';
import '../../core/widget/status_message.dart';
import '../cart/widget/cart_line.dart';
import '../home/cubit/tab_cubit.dart';
import '../order_details/order_details.dart';
import 'cubit/orders_cubit.dart';
import 'model/order_model.dart';

/// Demo orders from this phone, newest first.
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrdersCubit>().state;
    final margin = pageMargin(context, maxWidth: 640);
    return Scaffold(
      appBar: AppBar(title: const Text('Orders')),
      body: orders.isEmpty
          ? StatusMessage(
              title: 'No orders yet',
              message: 'Demo orders that you place are kept on this phone.',
              actionLabel: 'Go to the shop',
              onAction: () => openTab(context, HomeTab.shop),
            )
          : ListView.separated(
              padding: EdgeInsets.fromLTRB(margin, 8, margin, 24),
              itemCount: orders.length,
              separatorBuilder: (_, _) => const Divider(height: 24),
              itemBuilder: (context, index) => _OrderTile(orders[index]),
            ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile(this.order);

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final date = MaterialLocalizations.of(context)
        .formatMediumDate(order.placedAt);
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => openPage<void>(context, OrderDetailsScreen(order: order)),
      child: Row(
        children: [
          ProductThumbnail(product: order.lines.first.product, opens: false),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Order #${order.number}',
                  style: theme.textTheme.titleMedium,
                ),
                Text(date, style: muted),
                const SizedBox(height: 4),
                Text(
                  '${countOf(order.count, 'item')} · '
                  '${formatPrice(order.totalCents)}',
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}
