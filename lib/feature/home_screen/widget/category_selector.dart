import 'package:flutter/material.dart';

import '../../../core/widget/mascot.dart';
import '../../../core/widget/page_body.dart';
import '../../../core/widget/product_image.dart';
import '../cubit/product_cubit.dart';

/// The categories of the catalog, each with a photo of one of its products.
class CategorySelector extends StatelessWidget {
  const CategorySelector({
    super.key,
    required this.catalog,
    required this.onSelected,
  });

  final ProductState catalog;

  /// Called with null for every category.
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: pageMargin(context) - 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final category in [null, ...catalog.categories])
            _CategoryTile(
              label: category ?? 'All',
              selected: category == catalog.filter.category,
              onTap: () => onSelected(category),
              picture: category == null
                  ? const Mascot(size: 64)
                  : ProductImage(
                      url: catalog.products
                          .firstWhere((p) => p.category == category)
                          .image,
                      label: '',
                    ),
            ),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.picture,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget picture;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 76),
            child: Column(
              children: [
                AnimatedContainer(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 180),
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      width: 2,
                      color: selected
                          ? theme.colorScheme.primary
                          : Colors.transparent,
                    ),
                  ),
                  child: ClipOval(
                    child: SizedBox.square(dimension: 64, child: picture),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
