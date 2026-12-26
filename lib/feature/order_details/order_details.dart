import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/formatters.dart';
import '../../core/widget/mascot.dart';
import '../../core/widget/open_page.dart';
import '../../core/widget/page_body.dart';
import '../cart/cart_screen.dart';
import '../cart/cubit/cart_cubit.dart';
import '../cart/model/bag_line.dart';
import '../cart/widget/cart_line.dart';
import '../home/cubit/tab_cubit.dart';
import '../home_screen/cubit/product_cubit.dart';
import '../orders/model/order_model.dart';

/// Summary of a demonstration order.
class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({
    super.key,
    required this.order,
    this.isNew = false,
  });

  final OrderModel order;

  /// True right after the order was placed.
  final bool isNew;

  void _buyAgain(BuildContext context) {
    final catalog = context.read<ProductCubit>().state;
    final available = [
      for (final line in order.lines)
        if (catalog.byId.containsKey(line.product.id))
          BagLine(
            productId: line.product.id,
            size: line.size,
            quantity: line.quantity,
          ),
    ];
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    if (available.isEmpty) {
      showNotice(messenger, 'These products are not in the shop any more.');
      return;
    }
    final bag = context.read<CartCubit>();
    final before = bag.count;
    final adding = bag.addAll(available);
    if (bag.count == before) {
      showNotice(messenger, 'Your bag cannot take more of this');
      return;
    }
    unawaited(
      adding.then((done) {
        if (!done) showNotice(messenger, 'Could not update your bag.');
      }),
    );
    showNotice(
      messenger,
      available.length == order.lines.length
          ? 'Added to your bag'
          : 'Added what the shop still has',
      action: 'View bag',
      onAction: () => navigator.push(
        MaterialPageRoute<void>(builder: (_) => const CartScreen()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final muted = text.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final margin = pageMargin(context, maxWidth: 640);
    final date = MaterialLocalizations.of(context)
        .formatMediumDate(order.placedAt);
    return Scaffold(
      appBar: AppBar(title: Text('Order #${order.number}')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(margin, 8, margin, 24),
        children: [
          if (isNew) ...[
            const Center(child: Mascot(size: 104)),
            const SizedBox(height: 16),
            Text(
              'Thank you! Your order is placed.',
              textAlign: TextAlign.center,
              style: text.headlineSmall,
            ),
            const SizedBox(height: 8),
          ],
          Text(
            '$date. This is a demo: nothing was charged and nothing will be '
            'delivered.',
            textAlign: isNew ? TextAlign.center : TextAlign.start,
            style: muted,
          ),
          const Divider(height: 32),
          for (final line in order.lines) ...[
            MergeSemantics(
              child: Row(
                children: [
                  ProductThumbnail(product: line.product, opens: false),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(line.product.name, style: text.titleMedium),
                        Text(
                          [
                            if (line.size != null) 'Size ${line.size}',
                            '${line.quantity} × '
                                '${formatPrice(line.product.priceCents)}',
                          ].join(', '),
                          style: muted,
                        ),
                        const SizedBox(height: 4),
                        Text(formatPrice(line.totalCents)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 32),
          ],
          TotalRow(cents: order.totalCents),
          const SizedBox(height: 24),
          if (isNew)
            FilledButton(
              onPressed: () => openTab(context, HomeTab.shop),
              child: const Text('Continue shopping'),
            )
          else
            FilledButton(
              onPressed: () => _buyAgain(context),
              child: const Text('Buy again'),
            ),
        ],
      ),
    );
  }
}
