import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/color_manager/color_manager.dart';
import '../../core/utils/formatters.dart';
import '../../core/widget/button_1.dart';
import '../../core/widget/product_image.dart';
import '../cart/cart_screen.dart';
import '../cart/cubit/cart_cubit.dart';
import '../cart/widget/cart_button.dart';
import '../home_screen/model/product_model.dart';
import '../home_screen/widget/favorite_toggle_icon.dart';

class ShowDetailsScreen extends StatefulWidget {
  final ProductModel product;
  const ShowDetailsScreen({super.key, required this.product});

  @override
  State<ShowDetailsScreen> createState() => _ShowDetailsScreenState();
}

class _ShowDetailsScreenState extends State<ShowDetailsScreen> {
  late String? _size = widget.product.sizes.firstOrNull;

  void _addToBag() {
    context.read<CartCubit>().add(widget.product, size: _size);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${widget.product.name} added to your bag'),
          // A snack bar with an action stays open by default. Keep that only
          // for people using assistive navigation.
          persist: MediaQuery.accessibleNavigationOf(context),
          action: SnackBarAction(
            label: 'View bag',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const CartScreen()),
            ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Details'),
        actions: [
          FavoriteToggleIcon(product: product),
          const CartButton(),
          const SizedBox(width: 12),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.4,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: ProductImage(
                url: product.image,
                label: product.name,
                fit: BoxFit.contain,
                background: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  product.name,
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(formatPrice(product.price), style: textTheme.titleLarge),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            product.description,
            style: textTheme.bodyLarge?.copyWith(color: Colors.grey.shade700),
          ),
          if (product.sizes.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text('Choose size', style: textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final size in product.sizes)
                  ChoiceChip(
                    label: Text(size),
                    selected: size == _size,
                    showCheckmark: false,
                    selectedColor: ColorManager.darkGray,
                    backgroundColor: ColorManager.secondaryColor,
                    side: BorderSide.none,
                    labelStyle: TextStyle(
                      color: size == _size
                          ? Colors.white
                          : ColorManager.darkGray,
                      fontWeight: FontWeight.w600,
                    ),
                    padding: const EdgeInsets.all(12),
                    onSelected: (_) => setState(() => _size = size),
                  ),
              ],
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: Button1(text: 'Add to bag', onTab: _addToBag),
      ),
    );
  }
}
