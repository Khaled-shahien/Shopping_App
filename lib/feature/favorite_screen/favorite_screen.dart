import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/widget/page_body.dart';
import '../../core/widget/status_message.dart';
import '../authentication/cubit/logic.dart';
import '../home/cubit/tab_cubit.dart';
import '../home_screen/cubit/product_cubit.dart';
import '../home_screen/widget/catalog_status.dart';
import '../home_screen/widget/product_grid.dart';
import 'cubit/favorites_cubit.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  /// Null for every category.
  String? _chosen;

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<ProductCubit>().state;
    final favorites = context.watch<FavoritesCubit>();
    final isLoading = context.select(
      (UserCubit users) => users.state.isLoading,
    );

    final all = catalog.products.where(favorites.isFavorite).toList();
    final categories = [
      for (final category in catalog.categories)
        if (all.any((product) => product.category == category)) category,
    ];
    // The last favorite of a category may just have gone.
    final category = categories.contains(_chosen) ? _chosen : null;
    final shown = category == null
        ? all
        : all.where((product) => product.category == category).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: favorites.state.isEmpty && isLoading
          ? const StatusMessage(
              title: 'Getting your favorites',
              message: 'The first time on a phone, this needs a connection.',
              isWaiting: true,
            )
          : favorites.state.isEmpty
          ? StatusMessage(
              title: 'No favorites yet',
              message: 'Tap the heart on a product to keep it here.',
              actionLabel: 'Go to the shop',
              onAction: () => openTab(context, HomeTab.shop),
            )
          : catalogStatus(context, catalog) ??
                (all.isEmpty
                    ? const StatusMessage(
                        title: 'Not in the shop right now',
                        message:
                            'Your favorites show up here again when they are '
                            'back.',
                      )
                    : CustomScrollView(
                        slivers: [
                          if (categories.length > 1)
                            SliverPadding(
                              padding: EdgeInsets.fromLTRB(
                                pageMargin(context),
                                4,
                                pageMargin(context),
                                0,
                              ),
                              sliver: SliverToBoxAdapter(
                                child: Wrap(
                                  spacing: 8,
                                  children: [
                                    for (final option in [null, ...categories])
                                      ChoiceChip(
                                        label: Text(option ?? 'All'),
                                        selected: option == category,
                                        onSelected: (_) =>
                                            setState(() => _chosen = option),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          const SliverPadding(
                            padding: EdgeInsets.only(top: 12),
                          ),
                          SliverProductGrid(products: shown, undoRemoval: true),
                          const SliverPadding(
                            padding: EdgeInsets.only(bottom: 24),
                          ),
                        ],
                      )),
    );
  }
}
