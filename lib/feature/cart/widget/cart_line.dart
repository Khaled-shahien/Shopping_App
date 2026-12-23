import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widget/product_image.dart';
import '../cubit/cart_cubit.dart';
import '../model/cart_item.dart';

/// One bag line. Quantity controls are hidden when [editable] is false.
class CartLine extends StatelessWidget {
  const CartLine({super.key, required this.item, this.editable = true});

  final CartItem item;
  final bool editable;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CartCubit>();
    final size = item.size;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox.square(
              dimension: 80,
              child: ProductImage(
                url: item.product.image,
                label: item.product.name,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                if (size != null) Text('Size: $size'),
                const SizedBox(height: 4),
                Text(formatPrice(item.total)),
                if (editable)
                  Row(
                    children: [
                      IconButton(
                        tooltip: item.quantity == 1
                            ? 'Remove ${item.product.name}'
                            : 'Decrease quantity',
                        icon: Icon(
                          item.quantity == 1
                              ? Icons.delete_outline
                              : Icons.remove,
                        ),
                        onPressed: () =>
                            cubit.setQuantity(item.key, item.quantity - 1),
                      ),
                      Text('${item.quantity}'),
                      IconButton(
                        tooltip: 'Increase quantity',
                        icon: const Icon(Icons.add),
                        onPressed: item.quantity >= CartCubit.maxQuantity
                            ? null
                            : () => cubit.setQuantity(
                                item.key,
                                item.quantity + 1,
                              ),
                      ),
                    ],
                  )
                else
                  Text('Quantity: ${item.quantity}'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
