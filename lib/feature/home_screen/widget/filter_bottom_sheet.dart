import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/formatters.dart';
import '../cubit/product_cubit.dart';
import '../model/product_filter.dart';

/// Order and price range. The button says how many products they leave.
class FilterBottomSheet extends StatefulWidget {
  const FilterBottomSheet({super.key});

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  static const _step = 1000;

  late final ProductCubit _cubit = context.read<ProductCubit>();
  late ProductFilter _filter = _cubit.state.filter;

  // The slider ends at the most expensive product, rounded up to a step, so
  // that its last position never hides anything.
  late final int _limit = (_cubit.state.highestCents / _step)
      .ceil()
      .clamp(1, 1 << 20)
      .toInt();

  RangeValues get _range => RangeValues(
    ((_filter.minCents ?? 0) / _step).clamp(0, _limit).toDouble(),
    ((_filter.maxCents ?? _limit * _step) / _step).clamp(0, _limit).toDouble(),
  );

  void _setRange(RangeValues range) => setState(() {
    final from = range.start.round();
    final to = range.end.round();
    _filter = _filter.withPrice(
      from == 0 ? null : from * _step,
      to >= _limit ? null : to * _step,
    );
  });

  void _apply(ProductFilter filter) {
    _cubit.show(filter);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final range = _range;
    String price(double value) => formatShortPrice(value.round() * _step);
    final found = _filter.apply(_cubit.state.products).length;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text('Sort and price', style: text.headlineSmall),
          ),
          const SizedBox(height: 20),
          Text('Order', style: text.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final sort in ProductSort.values)
                ChoiceChip(
                  label: Text(sort.label),
                  selected: sort == _filter.sort,
                  onSelected: (_) =>
                      setState(() => _filter = _filter.withSort(sort)),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Price: ${price(range.start)} to ${price(range.end)}',
            style: text.titleMedium,
          ),
          RangeSlider(
            values: range,
            max: _limit.toDouble(),
            divisions: _limit,
            labels: RangeLabels(price(range.start), price(range.end)),
            semanticFormatterCallback: price,
            onChanged: _setRange,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => _apply(_filter),
            child: Text('Show ${countOf(found, 'product')}'),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: _filter.hasPrice || _filter.sort != ProductSort.featured
                ? () => _apply(
                    _filter
                        .withPrice(null, null)
                        .withSort(ProductSort.featured),
                  )
                : null,
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}
