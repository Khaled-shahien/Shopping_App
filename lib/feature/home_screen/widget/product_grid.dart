import 'package:flutter/material.dart';

import '../../../core/widget/page_body.dart';
import '../model/product_model.dart';
import 'product_card.dart';

/// Products in as many columns as fit. Large text needs wider cards, so it
/// gets fewer columns.
class SliverProductGrid extends StatelessWidget {
  const SliverProductGrid({
    super.key,
    required this.products,
    this.undoRemoval = false,
  });

  final List<ProductModel> products;

  /// Offers to put a product back when its heart is cleared here.
  final bool undoRemoval;

  static const _spacing = 14.0;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: pageMargin(context)),
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.crossAxisExtent;
          final wanted = 150.0 * textScale.clamp(1.0, 1.6);
          final columns = ((width + _spacing) / (wanted + _spacing))
              .floor()
              .clamp(1, 4);
          final cardWidth = (width - _spacing * (columns - 1)) / columns;
          return SliverGrid.builder(
            itemCount: products.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: _spacing,
              mainAxisSpacing: 10,
              mainAxisExtent:
                  cardWidth * (columns == 1 ? 0.9 : 1.2) +
                  ProductCard.textHeight(context),
            ),
            itemBuilder: (context, index) => ProductCard(
              key: ValueKey(products[index].id),
              product: products[index],
              undoRemoval: undoRemoval,
            ),
          );
        },
      ),
    );
  }
}
