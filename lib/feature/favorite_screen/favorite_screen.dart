import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/widget/status_message.dart';
import '../home_screen/cubit/product_cubit.dart';
import '../home_screen/widget/category_selector.dart';
import 'cubit/favorites_cubit.dart';
import 'widgets/favorite_item_card.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  String _category = ProductCubit.allCategories;

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<ProductCubit>();
    final favorites = context.watch<FavoritesCubit>();

    final all = catalog.products.where(favorites.isFavorite).toList();
    final shown = _category == ProductCubit.allCategories
        ? all
        : all.where((p) => p.category == _category).toList();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Favorites',
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            CategorySelector(
              selected: _category,
              onSelected: (value) => setState(() => _category = value),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: switch (catalog.state) {
                ProductLoading() => const Center(
                  child: CircularProgressIndicator(),
                ),
                ProductError(:final error) => StatusMessage(
                  icon: Icons.cloud_off_outlined,
                  title: 'Favorites could not be loaded',
                  message: error,
                  actionLabel: 'Try again',
                  onAction: catalog.getProducts,
                ),
                _ when shown.isEmpty => StatusMessage(
                  icon: Icons.favorite_border,
                  title: all.isEmpty
                      ? 'No favorites yet'
                      : 'No favorites in $_category',
                  message: 'Tap the heart on a product to keep it here.',
                ),
                _ => ListView.builder(
                  itemCount: shown.length,
                  itemBuilder: (context, index) => FavoriteItemCard(
                    key: ValueKey(shown[index].key),
                    product: shown[index],
                  ),
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}
