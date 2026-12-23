import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widget/product_image.dart';
import '../../home_screen/model/product_model.dart';
import '../../home_screen/widget/favorite_toggle_icon.dart';
import '../../show_product_details/show_product_details.dart';

class FavoriteItemCard extends StatelessWidget {
  final ProductModel product;

  const FavoriteItemCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => ShowDetailsScreen(product: product),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox.square(
                    dimension: 88,
                    child: ProductImage(
                      url: product.image,
                      label: product.name,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        product.category,
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                      const SizedBox(height: 4),
                      Text(formatPrice(product.price)),
                    ],
                  ),
                ),
                FavoriteToggleIcon(product: product),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
