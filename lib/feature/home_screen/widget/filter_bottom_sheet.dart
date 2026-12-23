import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/widget/button_1.dart';
import '../cubit/product_cubit.dart';
import 'category_selector.dart';

class FilterBottomSheet extends StatefulWidget {
  const FilterBottomSheet({super.key});

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late final ProductCubit _cubit = context.read<ProductCubit>();

  // The slider ends at the most expensive product, rounded up to a step of
  // ten, so the maximum position never hides anything.
  late final double _limit = _cubit.highestPrice <= 0
      ? 10
      : (_cubit.highestPrice / 10).ceil() * 10;

  late String _category = _cubit.category;
  late double _price = (_cubit.maxPrice ?? _limit).clamp(0, _limit);

  @override
  Widget build(BuildContext context) {
    final titles = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Filter options', style: titles.titleLarge),
          const SizedBox(height: 16),
          Text('Category', style: titles.titleSmall),
          const SizedBox(height: 8),
          CategorySelector(
            selected: _category,
            onSelected: (value) => setState(() => _category = value),
          ),
          const SizedBox(height: 20),
          Text('Max price: \$${_price.round()}', style: titles.titleSmall),
          Slider(
            value: _price,
            max: _limit,
            divisions: (_limit / 10).round(),
            label: '\$${_price.round()}',
            onChanged: (value) => setState(() => _price = value),
          ),
          const SizedBox(height: 12),
          Button1(
            text: 'Apply filters',
            onTab: () {
              _cubit.filterProducts(
                category: _category,
                maxPrice: _price >= _limit ? null : _price,
              );
              Navigator.pop(context);
            },
          ),
          Center(
            child: TextButton(
              onPressed: () {
                _cubit.clearFilters();
                Navigator.pop(context);
              },
              child: const Text('Clear filters'),
            ),
          ),
        ],
      ),
    );
  }
}
