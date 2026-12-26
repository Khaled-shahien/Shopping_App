import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widget/product_image.dart';
import '../home_screen/model/product_model.dart';

/// The photo of [product] on the whole screen, to zoom and move.
class PhotoScreen extends StatelessWidget {
  const PhotoScreen({super.key, required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: ShopColors.of(context).photo,
    appBar: AppBar(
      backgroundColor: Colors.transparent,
      foregroundColor: brandInk,
      // Dark icons: the page is light in both themes.
      systemOverlayStyle: buildAppTheme().appBarTheme.systemOverlayStyle,
      leading: const CloseButton(),
    ),
    body: InteractiveViewer(
      maxScale: 4,
      child: ProductImage(
        url: product.image,
        label: 'Photo of ${product.name}',
        fit: BoxFit.contain,
        iconSize: 72,
      ),
    ),
  );
}
