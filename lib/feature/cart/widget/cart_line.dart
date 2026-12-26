import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widget/open_page.dart';
import '../../../core/widget/product_image.dart';
import '../../favorite_screen/cubit/favorites_cubit.dart';
import '../../home_screen/model/product_model.dart';
import '../../show_product_details/show_product_details.dart';
import '../cubit/cart_cubit.dart';
import '../model/bag_line.dart';

/// One line of the bag. Without a [product] the shop no longer has it.
class CartLine extends StatelessWidget {
  const CartLine({super.key, required this.line, required this.product});

  final BagLine line;
  final ProductModel? product;

  String get _name => product?.name ?? 'the product';

  Future<void> _setQuantity(BuildContext context, int quantity) async {
    final messenger = ScaffoldMessenger.of(context);
    final bag = context.read<CartCubit>();
    final change = bag.setQuantity(line, quantity);
    if (quantity == 0) {
      showNotice(
        messenger,
        product == null ? 'Removed from your bag' : 'Removed $_name',
        action: 'Undo',
        onAction: () => unawaited(bag.restore([line])),
      );
    }
    if (!await change) showNotice(messenger, 'Could not update your bag.');
  }

  Future<void> _moveToFavorites(
    BuildContext context,
    ProductModel product,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final bag = context.read<CartCubit>();
    final favorites = context.read<FavoritesCubit>();
    final wasFavorite = favorites.isFavorite(product);
    showNotice(
      messenger,
      '${product.name} moved to your favorites',
      action: 'Undo',
      onAction: () {
        unawaited(bag.restore([line]));
        if (!wasFavorite && favorites.isFavorite(product)) {
          unawaited(favorites.toggle(product));
        }
      },
    );
    final done = await Future.wait([
      if (!wasFavorite) favorites.toggle(product),
      bag.setQuantity(line, 0),
    ]);
    if (done.contains(false)) {
      if (!bag.isClosed) unawaited(bag.restore([line]));
      showNotice(messenger, 'Could not move it to your favorites.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final product = this.product;
    final size = line.size;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProductThumbnail(product: product),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product?.name ?? 'No longer in the shop',
                style: theme.textTheme.titleMedium,
              ),
              if (size != null) Text('Size $size', style: muted),
              if (product != null) ...[
                const SizedBox(height: 2),
                Text(
                  formatPrice(product.priceCents * line.quantity),
                  style: theme.textTheme.titleMedium,
                ),
                if (line.quantity > 1)
                  Text('${formatPrice(product.priceCents)} each', style: muted),
              ],
              Transform.translate(
                // Lines the icon up with the text above it.
                offset: const Offset(-12, 0),
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    IconButton(
                      tooltip: product == null || line.quantity == 1
                          ? 'Remove $_name'
                          : 'One less $_name',
                      icon: Icon(
                        product == null || line.quantity == 1
                            ? Icons.delete_outline
                            : Icons.remove,
                      ),
                      onPressed: () => _setQuantity(
                        context,
                        product == null ? 0 : line.quantity - 1,
                      ),
                    ),
                    if (product != null) ...[
                      ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 24),
                        child: Text(
                          '${line.quantity}',
                          textAlign: TextAlign.center,
                          semanticsLabel: 'Quantity ${line.quantity}',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      IconButton(
                        tooltip: 'One more $_name',
                        icon: const Icon(Icons.add),
                        onPressed: line.quantity >= BagLine.maxQuantity
                            ? null
                            : () => _setQuantity(context, line.quantity + 1),
                      ),
                      IconButton(
                        tooltip: 'Move $_name to favorites',
                        icon: const Icon(Icons.favorite_border),
                        onPressed: () => _moveToFavorites(context, product),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The small photo in bag and order lines; opens the product.
class ProductThumbnail extends StatelessWidget {
  const ProductThumbnail({super.key, required this.product, this.opens = true});

  final ProductModel? product;

  /// False for a product that is not in the shop any more.
  final bool opens;

  @override
  Widget build(BuildContext context) {
    final product = this.product;
    final photo = ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 92,
        height: 112,
        child: ProductImage(url: product?.image ?? '', label: ''),
      ),
    );
    if (product == null || !opens) return photo;
    return Semantics(
      button: true,
      label: 'Open ${product.name}',
      child: GestureDetector(
        onTap: () =>
            openPage<void>(context, ShowDetailsScreen(product: product)),
        child: photo,
      ),
    );
  }
}
