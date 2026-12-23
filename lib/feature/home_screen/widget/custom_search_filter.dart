import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/color_manager/color_manager.dart';
import '../cubit/product_cubit.dart';
import 'filter_bottom_sheet.dart';

class CustomSearchFilter extends StatefulWidget {
  const CustomSearchFilter({super.key});

  @override
  State<CustomSearchFilter> createState() => _CustomSearchFilterState();
}

class _CustomSearchFilterState extends State<CustomSearchFilter> {
  late final TextEditingController _controller = TextEditingController(
    text: context.read<ProductCubit>().query,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductCubit>();
    return BlocListener<ProductCubit, ProductState>(
      // "Clear filters" resets the query from outside this field.
      listenWhen: (_, _) => cubit.query.isEmpty,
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
                onChanged: cubit.searchProducts,
                onTapOutside: (_) => FocusScope.of(context).unfocus(),
                decoration: InputDecoration(
                  hintText: 'What do you need?',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: value.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _controller.clear();
                            cubit.searchProducts('');
                          },
                        ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            tooltip: 'Filter products',
            style: IconButton.styleFrom(
              backgroundColor: ColorManager.darkGray,
              minimumSize: const Size.square(50),
            ),
            icon: const Icon(Icons.tune),
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              useSafeArea: true,
              showDragHandle: true,
              backgroundColor: Colors.white,
              builder: (_) => const FilterBottomSheet(),
            ),
          ),
        ],
      ),
    );
  }
}
