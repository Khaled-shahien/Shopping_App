import 'package:flutter_bloc/flutter_bloc.dart';

import '../../home_screen/model/product_model.dart';
import '../model/cart_item.dart';

class CartState {
  const CartState([this.items = const []]);

  final List<CartItem> items;

  bool get isEmpty => items.isEmpty;
  int get count => items.fold(0, (sum, item) => sum + item.quantity);
  double get total => items.fold(0, (sum, item) => sum + item.total);
}

/// Shopping bag kept in memory for the current session.
class CartCubit extends Cubit<CartState> {
  CartCubit() : super(const CartState());

  static const maxQuantity = 10;

  void add(ProductModel product, {String? size}) {
    final item = CartItem(product: product, size: size);
    final index = state.items.indexWhere((i) => i.key == item.key);
    if (index == -1) {
      emit(CartState([...state.items, item]));
    } else {
      setQuantity(item.key, state.items[index].quantity + 1);
    }
  }

  /// Zero or less removes the line; larger values stop at [maxQuantity].
  void setQuantity(String key, int quantity) {
    if (quantity <= 0) return remove(key);
    final capped = quantity > maxQuantity ? maxQuantity : quantity;
    emit(
      CartState([
        for (final item in state.items)
          item.key == key ? item.copyWith(quantity: capped) : item,
      ]),
    );
  }

  void remove(String key) =>
      emit(CartState(state.items.where((i) => i.key != key).toList()));

  void clear() => emit(const CartState());
}
