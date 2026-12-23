import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/widget/status_message.dart';
import 'cubit/product_cubit.dart';
import 'widget/category_selector.dart';
import 'widget/custom_home_app_bar.dart';
import 'widget/custom_search_filter.dart';
import 'widget/product_card.dart';

class HomeScreenProduct extends StatefulWidget {
  final String name;
  const HomeScreenProduct({super.key, required this.name});

  @override
  State<HomeScreenProduct> createState() => _HomeScreenProductState();
}

class _HomeScreenProductState extends State<HomeScreenProduct> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<ProductCubit>();
    if (cubit.products.isEmpty) cubit.getProducts();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<ProductCubit>();
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: cubit.getProducts,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
              sliver: SliverList.list(
                children: [
                  CustomHomeAppBar(name: widget.name),
                  const SizedBox(height: 20),
                  const CustomSearchFilter(),
                  const SizedBox(height: 16),
                  CategorySelector(
                    selected: cubit.category,
                    onSelected: cubit.filterProductsByType,
                  ),
                ],
              ),
            ),
            switch (cubit.state) {
              ProductInitial() || ProductLoading() => const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              ),
              ProductError(:final error) => SliverFillRemaining(
                hasScrollBody: false,
                child: StatusMessage(
                  icon: Icons.cloud_off_outlined,
                  title: 'Products could not be loaded',
                  message: error,
                  actionLabel: 'Try again',
                  onAction: cubit.getProducts,
                ),
              ),
              ProductSuccess(:final products) when products.isEmpty =>
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: StatusMessage(
                    icon: Icons.search_off,
                    title: 'No products found',
                    message: cubit.hasFilters
                        ? 'Try another search or remove some filters.'
                        : 'The catalog is empty right now.',
                    actionLabel: cubit.hasFilters ? 'Clear filters' : null,
                    onAction: cubit.clearFilters,
                  ),
                ),
              ProductSuccess(:final products) => SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                sliver: SliverGrid.builder(
                  itemCount: products.length,
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 240,
                    // Leaves room for the two text lines at large font sizes.
                    mainAxisExtent:
                        190 + MediaQuery.textScalerOf(context).scale(50),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemBuilder: (context, index) => ProductCard(
                    key: ValueKey(products[index].key),
                    product: products[index],
                  ),
                ),
              ),
            },
          ],
        ),
      ),
    );
  }
}
