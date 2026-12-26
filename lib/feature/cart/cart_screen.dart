import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/formatters.dart';
import '../../core/widget/open_page.dart';
import '../../core/widget/page_body.dart';
import '../../core/widget/status_message.dart';
import '../authentication/cubit/logic.dart';
import '../home/cubit/tab_cubit.dart';
import '../home_screen/cubit/product_cubit.dart';
import '../home_screen/widget/catalog_status.dart';
import '../order_details/order_details.dart';
import '../orders/cubit/orders_cubit.dart';
import '../orders/model/order_model.dart';
import 'cubit/cart_cubit.dart';
import 'widget/cart_line.dart';

/// The bag, as a tab and as a page above a product.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  void _placeOrder(BuildContext context, List<OrderLine> lines) {
    final bag = context.read<CartCubit>();
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    final ordered = bag.state
        .where(
          (line) => lines.any(
            (other) =>
                other.product.id == line.productId && other.size == line.size,
          ),
        )
        .toList();
    final order = context.read<OrdersCubit>().place(lines);
    unawaited(
      bag.removeAll(ordered).then((done) {
        if (!done) showNotice(messenger, 'Could not empty your bag.');
      }),
    );
    unawaited(
      openPage<void>(context, OrderDetailsScreen(order: order, isNew: true)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bag = context.watch<CartCubit>().state;
    final catalog = context.watch<ProductCubit>().state;
    final isLoading = context.select(
      (UserCubit users) => users.state.isLoading,
    );
    final theme = Theme.of(context);
    final margin = pageMargin(context, maxWidth: 640);
    final lines = [
      for (final line in bag)
        if (catalog.byId[line.productId] case final product?)
          OrderLine(product: product, size: line.size, quantity: line.quantity),
    ];
    final total = lines.fold(0, (sum, line) => sum + line.totalCents);
    final isReady = bag.isNotEmpty && catalog.status == CatalogStatus.ready;

    return Scaffold(
      appBar: AppBar(title: const Text('Your bag')),
      body: bag.isEmpty && isLoading
          ? const StatusMessage(
              title: 'Getting your bag',
              message: 'The first time on a phone, this needs a connection.',
              isWaiting: true,
            )
          : bag.isEmpty
          ? StatusMessage(
              title: 'Your bag is empty',
              message: 'Add something you like and it will wait for you here.',
              actionLabel: 'Go to the shop',
              onAction: () => openTab(context, HomeTab.shop),
            )
          : catalogStatus(context, catalog) ??
                ListView.separated(
                  padding: EdgeInsets.fromLTRB(margin, 8, margin, 16),
                  itemCount: bag.length,
                  separatorBuilder: (_, _) => const Divider(height: 24),
                  itemBuilder: (context, index) => CartLine(
                    key: ValueKey(bag[index].key),
                    line: bag[index],
                    product: catalog.byId[bag[index].productId],
                  ),
                ),
      bottomNavigationBar: !isReady
          ? null
          : DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
              ),
              child: SafeArea(
                minimum: EdgeInsets.fromLTRB(margin, 14, margin, 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TotalRow(cents: total),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: lines.isEmpty
                          ? null
                          : () => _placeOrder(context, lines),
                      child: const Text('Place demo order'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

/// "Total" and the amount, on two lines when the text is large.
class TotalRow extends StatelessWidget {
  const TotalRow({super.key, required this.cents});

  final int cents;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('Total', style: text.titleMedium),
          Text(formatPrice(cents), style: text.headlineSmall),
        ],
      ),
    );
  }
}
