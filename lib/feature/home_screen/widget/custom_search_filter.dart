import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/product_cubit.dart';
import '../model/product_filter.dart';
import 'filter_bottom_sheet.dart';

/// The search field and the button for sorting and prices.
class CustomSearchFilter extends StatefulWidget {
  const CustomSearchFilter({super.key});

  @override
  State<CustomSearchFilter> createState() => _CustomSearchFilterState();
}

class _CustomSearchFilterState extends State<CustomSearchFilter> {
  late final TextEditingController _controller = TextEditingController(
    text: context.read<ProductCubit>().state.filter.query,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductCubit>();
    final filter = context.select<ProductCubit, ProductFilter>(
      (cubit) => cubit.state.filter,
    );
    final narrowed = filter.hasPrice || filter.sort != ProductSort.featured;
    return BlocListener<ProductCubit, ProductState>(
      // "Show everything" resets the search from outside this field.
      listenWhen: (before, after) =>
          before.filter.query.isNotEmpty && after.filter.query.isEmpty,
      listener: (context, state) {
        if (_controller.text.trim().isNotEmpty) _controller.clear();
      },
      child: Row(
        children: [
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: _controller,
              builder: (context, value, _) => TextField(
                controller: _controller,
                textInputAction: TextInputAction.search,
                onChanged: cubit.search,
                onTapOutside: (_) =>
                    FocusManager.instance.primaryFocus?.unfocus(),
                decoration: InputDecoration(
                  hintText: 'Search the shop',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: value.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _controller.clear();
                            cubit.search('');
                          },
                        ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          IconButton.filled(
            tooltip: narrowed ? 'Sort and price, in use' : 'Sort and price',
            style: IconButton.styleFrom(minimumSize: const Size.square(52)),
            icon: Badge(
              isLabelVisible: narrowed,
              smallSize: 9,
              backgroundColor: const Color(0xFFF04D47),
              child: const Icon(Icons.tune),
            ),
            onPressed: () {
              FocusManager.instance.primaryFocus?.unfocus();
              showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                builder: (_) => const FilterBottomSheet(),
              );
            },
          ),
        ],
      ),
    );
  }
}
