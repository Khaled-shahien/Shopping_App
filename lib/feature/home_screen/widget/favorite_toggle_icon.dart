import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widget/open_page.dart';
import '../../favorite_screen/cubit/favorites_cubit.dart';
import '../model/product_model.dart';

class FavoriteToggleIcon extends StatelessWidget {
  const FavoriteToggleIcon({
    super.key,
    required this.product,
    this.undoRemoval = false,
  });

  final ProductModel product;
  final bool undoRemoval;

  Future<void> _toggle(BuildContext context) async {
    unawaited(HapticFeedback.selectionClick());
    final messenger = ScaffoldMessenger.of(context);
    final favorites = context.read<FavoritesCubit>();
    final removing = favorites.isFavorite(product);
    final change = favorites.toggle(product);
    if (removing && undoRemoval) {
      showNotice(
        messenger,
        'Removed ${product.name}',
        action: 'Undo',
        onAction: () {
          if (!favorites.isFavorite(product)) {
            unawaited(favorites.toggle(product));
          }
        },
      );
    }
    if (await change) return;
    showNotice(messenger, 'Could not update your favorites.');
  }

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.select<FavoritesCubit, bool>(
      (cubit) => cubit.isFavorite(product),
    );
    return IconButton(
      // White in both themes: it lies on a photo.
      style: IconButton.styleFrom(
        backgroundColor: Colors.white,
        fixedSize: const Size.square(40),
        minimumSize: const Size.square(40),
        padding: EdgeInsets.zero,
      ),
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
          size: 22,
          color: isFavorite ? ShopColors.of(context).heart : brandInk,
        ),
      ),
    );
  }
}
