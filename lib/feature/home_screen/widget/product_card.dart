import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widget/open_page.dart';
import '../../../core/widget/product_image.dart';
import '../../show_product_details/show_product_details.dart';
import '../model/product_model.dart';
import 'favorite_toggle_icon.dart';

/// A photo with a heart on it, and the name and price below.
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    this.undoRemoval = false,
    this.showHeart = true,
  });

  final ProductModel product;
  final bool undoRemoval;
  final bool showHeart;

  static const _nameSize = 15.0;
  static const _priceSize = 14.0;
  static const _lineHeight = 1.3;

  /// Room for two lines of the name and one for the price.
  static double textHeight(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(_nameSize) * _lineHeight * 2 +
      MediaQuery.textScalerOf(context).scale(_priceSize) * _lineHeight +
      14;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Stack(
      children: [
        Positioned.fill(
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () =>
                openPage<void>(context, ShowDetailsScreen(product: product)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: ProductImage(url: product.image, label: ''),
                  ),
                ),
                SizedBox(
                  height: textHeight(context),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: _nameSize,
                            fontWeight: FontWeight.w500,
                            height: _lineHeight,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          formatPrice(product.priceCents),
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: _priceSize,
                            fontWeight: FontWeight.w700,
                            height: _lineHeight,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (showHeart)
          PositionedDirectional(
            end: 4,
            top: 4,
            child: FavoriteToggleIcon(
              product: product,
              undoRemoval: undoRemoval,
            ),
          ),
      ],
    );
  }
}
