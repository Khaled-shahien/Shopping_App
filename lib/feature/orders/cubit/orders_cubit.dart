import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cart/model/cart_item.dart';
import '../model/order_model.dart';

/// Demo orders placed during this session, newest first.
class OrdersCubit extends Cubit<List<OrderModel>> {
  OrdersCubit({DateTime Function()? now})
    : _now = now ?? DateTime.now,
      super(const []);

  final DateTime Function() _now;

  OrderModel place(List<CartItem> items) {
    if (items.isEmpty) throw ArgumentError('An order needs at least one item');
    final order = OrderModel(
      number: state.length + 1,
      items: List.unmodifiable(items),
      placedAt: _now(),
    );
    emit([order, ...state]);
    return order;
  }

  void clear() => emit(const []);
}
