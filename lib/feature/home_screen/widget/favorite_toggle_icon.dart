import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/color_manager/color_manager.dart';
import '../../favorite_screen/cubit/favorites_cubit.dart';
import '../model/product_model.dart';

class FavoriteToggleIcon extends StatelessWidget {
  const FavoriteToggleIcon({super.key, required this.product});

  final ProductModel product;

  Future<void> _toggle(BuildContext context) async {
    HapticFeedback.selectionClick();
    final messenger = ScaffoldMessenger.of(context);
    final saved = await context.read<FavoritesCubit>().toggle(product);
    if (saved) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Could not update your favorites.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.select<FavoritesCubit, bool>(
      (cubit) => cubit.isFavorite(product),
    );
    return IconButton(
      style: IconButton.styleFrom(backgroundColor: Colors.white),
      tooltip: isFavorite
          ? 'Remove ${product.name} from favorites'
          : 'Add ${product.name} to favorites',
      onPressed: () => _toggle(context),
      icon: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 200),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Icon(
          isFavorite ? Icons.favorite : Icons.favorite_border,
          key: ValueKey(isFavorite),
          color: isFavorite ? ColorManager.darkGray : Colors.grey.shade600,
        ),
      ),
    );
  }
}
