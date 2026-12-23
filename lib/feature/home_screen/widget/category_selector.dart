import 'package:flutter/material.dart';
import 'package:shopping_app/core/color_manager/color_manager.dart';

/// Catalog categories with their icons, shared by the home chips, the filter
/// sheet and the favorites filter.
const productCategories = <String, IconData>{
  'All': Icons.local_fire_department,
  'Clothes': Icons.checkroom,
  'Shoes': Icons.directions_run,
  'Watches': Icons.watch,
  'Bags': Icons.backpack,
};

class CategorySelector extends StatelessWidget {
  const CategorySelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final MapEntry(key: label, value: icon)
              in productCategories.entries)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 10),
              child: ChoiceChip(
                avatar: Icon(
                  icon,
                  color: label == selected
                      ? Colors.white
                      : ColorManager.darkGray,
                ),
                label: Text(label),
                labelStyle: TextStyle(
                  color: label == selected
                      ? Colors.white
                      : ColorManager.darkGray,
                  fontWeight: FontWeight.w600,
                ),
                selected: label == selected,
                showCheckmark: false,
                selectedColor: ColorManager.darkGray,
                backgroundColor: ColorManager.secondaryColor,
                side: BorderSide.none,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                onSelected: (_) => onSelected(label),
              ),
            ),
        ],
      ),
    );
  }
}
