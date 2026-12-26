import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A product photo on its tile. The photo stays on the phone once it was
/// loaded, so it also shows without a connection.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.url,
    required this.label,
    this.fit = BoxFit.cover,
    this.iconSize = 28,
  });

  final String url;

  /// What a screen reader says; empty when the name is next to the photo.
  final String label;
  final BoxFit fit;
  final double iconSize;

  /// Replaces the network in tests.
  @visibleForTesting
  static WidgetBuilder? debugBuilder;

  @override
  Widget build(BuildContext context) {
    final tile = ShopColors.of(context).photo;
    final icon = Center(
      child: Icon(
        Icons.checkroom_outlined,
        size: iconSize,
        color: Colors.black45,
      ),
    );
    return Semantics(
      image: label.isNotEmpty,
      label: label.isEmpty ? null : label,
      child: ExcludeSemantics(
        child: ColoredBox(
          color: tile,
          child: SizedBox.expand(
            child: debugBuilder != null
                ? debugBuilder!(context)
                : LayoutBuilder(
                    builder: (context, constraints) => CachedNetworkImage(
                      imageUrl: url,
                      fit: fit,
                      color: tile,
                      colorBlendMode: BlendMode.multiply,
                      // Decode at the size shown, not at the source size.
                      memCacheWidth:
                          (constraints.maxWidth *
                                  MediaQuery.devicePixelRatioOf(context))
                              .round(),
                      fadeInDuration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 250),
                      placeholder: (_, _) => const SizedBox.expand(),
                      errorWidget: (_, _, _) => icon,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
