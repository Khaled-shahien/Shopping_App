import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../model/product_model.dart';

/// The opening of the shop: the promise of the first page and what the
/// catalog holds today.
class ShopBanner extends StatelessWidget {
  const ShopBanner({super.key, required this.products});

  final List<ProductModel> products;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final lowest = products
        .map((product) => product.priceCents)
        .reduce((a, b) => a < b ? a : b);
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: ColoredBox(
        color: brandInk,
        child: LayoutBuilder(
          builder: (context, constraints) => Stack(
            children: [
              PositionedDirectional(
                end: 0,
                top: 0,
                bottom: 0,
                width: constraints.maxWidth * 0.48,
                child: Image.asset(
                  'assets/onboarding1.jpg',
                  fit: BoxFit.cover,
                  alignment: const Alignment(0.35, 0),
                  excludeFromSemantics: true,
                ),
              ),
              Container(
                constraints: const BoxConstraints(minHeight: 176),
                width: constraints.maxWidth * 0.52,
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        'Find your best style',
                        style: text.headlineMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${countOf(products.length, 'piece')} '
                      'from ${formatPrice(lowest)}',
                      style: text.bodyMedium?.copyWith(
                        color: const Color(0xFFE3DDD4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
