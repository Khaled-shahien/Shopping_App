import '../../cart/model/cart_item.dart';

/// A demonstration order. Nothing is charged or shipped.
class OrderModel {
  const OrderModel({
    required this.number,
    required this.items,
    required this.placedAt,
  });

  final int number;
  final List<CartItem> items;
  final DateTime placedAt;

  double get total => items.fold(0, (sum, item) => sum + item.total);
  int get count => items.fold(0, (sum, item) => sum + item.quantity);
}
