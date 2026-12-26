import 'package:flutter/material.dart';

import '../../../core/widget/page_body.dart';
import '../model/product_model.dart';
import 'product_card.dart';

/// A title and a row of products that scrolls sideways.
class ProductStrip extends StatelessWidget {
  const ProductStrip({super.key, required this.title, required this.products});

  final String title;
  final List<ProductModel> products;

  static const _photoHeight = 150.0;

  @override
  Widget build(BuildContext context) {
    final margin = pageMargin(context);
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: margin),
          child: Semantics(
            header: true,
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: _photoHeight + ProductCard.textHeight(context),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: margin),
            itemCount: products.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) => SizedBox(
              width: 124 * textScale.clamp(1, 1.5),
              child: ProductCard(product: products[index], showHeart: false),
            ),
          ),
        ),
      ],
    );
  }
}
