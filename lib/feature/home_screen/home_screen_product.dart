import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/formatters.dart';
import '../../core/widget/open_page.dart';
import '../../core/widget/page_body.dart';
import '../../core/widget/status_message.dart';
import 'cubit/product_cubit.dart';
import 'cubit/recent_cubit.dart';
import 'model/product_filter.dart';
import 'widget/catalog_status.dart';
import 'widget/category_selector.dart';
import 'widget/custom_search_filter.dart';
import 'widget/product_grid.dart';
import 'widget/product_strip.dart';
import 'widget/shop_banner.dart';

/// The shop: search on top, then what is in it.
class HomeScreenProduct extends StatelessWidget {
  const HomeScreenProduct({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductCubit>();
    final catalog = context.watch<ProductCubit>().state;
    final margin = pageMargin(context);
    final status = catalogStatus(context, catalog);
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(margin, 12, margin, 10),
            child: const CustomSearchFilter(),
          ),
          Expanded(
            child:
                status ??
                RefreshIndicator(
                  onRefresh: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    if (await cubit.refresh() || !messenger.mounted) return;
                    showNotice(
                      messenger,
                      'Could not refresh. These are the last products we got.',
                    );
                  },
                  child: _Shelves(catalog: catalog),
                ),
          ),
        ],
      ),
    );
  }
}

class _Shelves extends StatelessWidget {
  const _Shelves({required this.catalog});

  final ProductState catalog;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductCubit>();
    final text = Theme.of(context).textTheme;
    final margin = pageMargin(context);
    final filter = catalog.filter;
    final shown = catalog.visible;
    // While somebody looks for something, only the answers matter.
    final browsing = filter.isDefault && catalog.products.isNotEmpty;
    final recent = [
      if (browsing)
        for (final id in context.watch<RecentCubit>().state) ?catalog.byId[id],
    ];
    return CustomScrollView(
      key: const PageStorageKey('shop'),
      physics: const AlwaysScrollableScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverList.list(
          children: [
            if (catalog.offline)
              Padding(
                padding: EdgeInsets.fromLTRB(margin, 0, margin, 12),
                child: const _OfflineNote(),
              ),
            if (browsing) ...[
              Padding(
                padding: EdgeInsets.symmetric(horizontal: margin),
                child: ShopBanner(products: catalog.products),
              ),
              const SizedBox(height: 20),
            ],
            if (catalog.categories.length > 1)
              CategorySelector(
                catalog: catalog,
                onSelected: cubit.showCategory,
              ),
            if (recent.isNotEmpty) ...[
              const SizedBox(height: 20),
              ProductStrip(title: 'Seen recently', products: recent),
            ],
            if (shown.isNotEmpty)
              Padding(
                padding: EdgeInsets.fromLTRB(margin, 12, margin - 8, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        liveRegion: !browsing,
                        child: Text(
                          browsing
                              ? 'Everything'
                              : countOf(shown.length, 'product'),
                          style: text.titleLarge,
                        ),
                      ),
                    ),
                    if (!filter.isDefault)
                      TextButton(
                        onPressed: cubit.clearFilters,
                        child: const Text('Show everything'),
                      )
                    else
                      const SizedBox(height: 48),
                  ],
                ),
              ),
          ],
        ),
        if (shown.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: _NothingFound(filter: filter),
          )
        else
          SliverProductGrid(products: shown),
        const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
      ],
    );
  }
}

class _NothingFound extends StatelessWidget {
  const _NothingFound({required this.filter});

  final ProductFilter filter;

  @override
  Widget build(BuildContext context) => filter.hidesProducts
      ? StatusMessage(
          title: 'Nothing found',
          message: filter.query.isEmpty
              ? 'No product fits this price and category.'
              : 'No product matches "${filter.query}".',
          actionLabel: 'Show everything',
          onAction: context.read<ProductCubit>().clearFilters,
        )
      : const StatusMessage(
          title: 'The shop is empty',
          message: 'New products will show up here.',
        );
}

class _OfflineNote extends StatelessWidget {
  const _OfflineNote();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Padding(
        padding: EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(Icons.cloud_off_outlined),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'No connection. These are the products saved on this phone; '
                'your changes are sent later.',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
