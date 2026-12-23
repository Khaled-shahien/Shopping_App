import 'package:flutter/material.dart';

/// A remote product photo with a placeholder while loading and an icon when
/// the image cannot be loaded.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.url,
    required this.label,
    this.fit = BoxFit.cover,
    this.background,
  });

  final String url;
  final String label;
  final BoxFit fit;

  /// Shown around the photo once it has loaded, when [fit] leaves space.
  final Color? background;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final ratio = MediaQuery.devicePixelRatioOf(context);
        final width = constraints.maxWidth;
        return Image.network(
          url,
          fit: fit,
          width: double.infinity,
          height: double.infinity,
          semanticLabel: label,
          // Decode at the size shown instead of the full source size.
          cacheWidth: width.isFinite && width > 0
              ? (width * ratio).round()
              : null,
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
            if (wasSynchronouslyLoaded) {
              return background == null
                  ? child
                  : ColoredBox(color: background!, child: child);
            }
            return ColoredBox(
              color: frame == null
                  ? Colors.grey.shade200
                  : background ?? Colors.grey.shade200,
              child: AnimatedOpacity(
                opacity: frame == null ? 0 : 1,
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 250),
                child: child,
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) => ColoredBox(
            color: Colors.grey.shade200,
            child: Center(
              child: Icon(
                Icons.image_not_supported_outlined,
                color: Colors.grey.shade600,
                semanticLabel: '$label, image unavailable',
              ),
            ),
          ),
        );
      },
    );
  }
}
