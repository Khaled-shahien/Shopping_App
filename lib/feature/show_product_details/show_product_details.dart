import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/formatters.dart';
import '../../core/widget/open_page.dart';
import '../../core/widget/page_body.dart';
import '../../core/widget/product_image.dart';
import '../cart/cart_screen.dart';
import '../cart/cubit/cart_cubit.dart';
import '../cart/widget/cart_button.dart';
import '../home_screen/cubit/product_cubit.dart';
import '../home_screen/cubit/recent_cubit.dart';
import '../home_screen/model/product_model.dart';
import '../home_screen/widget/favorite_toggle_icon.dart';
import '../home_screen/widget/product_strip.dart';
import 'photo_screen.dart';

class ShowDetailsScreen extends StatefulWidget {
  const ShowDetailsScreen({super.key, required this.product});

  final ProductModel product;

  @override
  State<ShowDetailsScreen> createState() => _ShowDetailsScreenState();
}

class _ShowDetailsScreenState extends State<ShowDetailsScreen> {
  final _sizesKey = GlobalKey();

  late final String? _usualSize = context.read<CartCubit>().usualSize(
    widget.product,
  );
  late String? _size = _usualSize;
  bool _sizeMissing = false;

  @override
  void initState() {
    super.initState();
    context.read<RecentCubit>().see(widget.product.id);
  }

  Future<void> _addToBag(ProductModel product) async {
    if (product.sizes.isNotEmpty && _size == null) {
      setState(() => _sizeMissing = true);
      await Scrollable.ensureVisible(
        _sizesKey.currentContext!,
        alignment: 0.5,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 250),
      );
      return;
    }

    final bag = context.read<CartCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final before = bag.count;
    final saving = bag.add(product, size: _size);
    final added = bag.count > before;
    showNotice(
      messenger,
      added
          ? '${product.name} added to your bag'
          : 'Your bag cannot take more of this',
      action: 'View bag',
      onAction: () => navigator.push(
        MaterialPageRoute<void>(builder: (_) => const CartScreen()),
      ),
    );
    if (added && !await saving) {
      showNotice(messenger, 'Could not update your bag.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<ProductCubit>().state;
    // The price may change while the page is open.
    final product = catalog.byId[widget.product.id] ?? widget.product;
    final similar = catalog.similarTo(product);
    final margin = pageMargin(context);
    final isWide = MediaQuery.sizeOf(context).width >= 720;
    final photo = _Photo(product: product);
    final facts = _facts(context, product);

    return Scaffold(
      appBar: AppBar(
        actions: [
          FavoriteToggleIcon(product: product),
          const SizedBox(width: 4),
          const CartButton(),
          const SizedBox(width: 12),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 4, bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: margin),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: photo),
                        const SizedBox(width: 32),
                        Expanded(child: facts),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [photo, const SizedBox(height: 20), facts],
                    ),
            ),
            if (similar.isNotEmpty) ...[
              const SizedBox(height: 32),
              ProductStrip(title: 'You may also like', products: similar),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: EdgeInsets.fromLTRB(margin, 8, margin, 16),
        child: FilledButton(
          onPressed: () => _addToBag(product),
          child: const Text('Add to bag'),
        ),
      ),
    );
  }

  Widget _facts(BuildContext context, ProductModel product) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final muted = text.bodyLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(product.name, style: text.headlineMedium),
        ),
        const SizedBox(height: 6),
        Text(
          formatPrice(product.priceCents),
          style: text.titleMedium?.copyWith(fontSize: 20),
        ),
        const SizedBox(height: 12),
        Text(product.description, style: muted),
        if (product.sizes.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(
            _size != null && _size == _usualSize
                ? 'Size: $_size, like last time'
                : _size == null
                ? 'Choose your size'
                : 'Size: $_size',
            key: _sizesKey,
            style: text.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final size in product.sizes)
                ChoiceChip(
                  label: ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 24),
                    child: Text(size, textAlign: TextAlign.center),
                  ),
                  tooltip: 'Size $size',
                  selected: size == _size,
                  onSelected: (_) => setState(() {
                    _size = size;
                    _sizeMissing = false;
                  }),
                ),
            ],
          ),
          if (_sizeMissing)
            Semantics(
              liveRegion: true,
              child: Text(
                'Please choose a size first.',
                style: text.bodyLarge?.copyWith(
                  color: theme.colorScheme.error,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ],
    );
  }
}

/// The photo of the product; a tap opens it full screen.
class _Photo extends StatelessWidget {
  const _Photo({required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final height = min(MediaQuery.sizeOf(context).height * 0.45, 520.0);
    return Semantics(
      button: true,
      label: 'Photo of ${product.name}, opens full screen',
      excludeSemantics: true,
      onTap: () => _open(context),
      child: GestureDetector(
        onTap: () => _open(context),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: SizedBox(
            height: height,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ProductImage(
                    url: product.image,
                    label: '',
                    fit: BoxFit.contain,
                    iconSize: 56,
                  ),
                ),
                const PositionedDirectional(
                  end: 14,
                  bottom: 14,
                  child: Icon(
                    Icons.zoom_out_map,
                    size: 20,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context) =>
      unawaited(openPage<void>(context, PhotoScreen(product: product)));
}
