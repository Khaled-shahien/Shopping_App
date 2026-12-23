import '../../home_screen/model/product_model.dart';

class CartItem {
  const CartItem({required this.product, this.size, this.quantity = 1});

  final ProductModel product;
  final String? size;
  final int quantity;

  /// The same product in another size is a separate line.
  String get key => '${product.key}|${size ?? ''}';

  double get total => product.price * quantity;

  CartItem copyWith({int? quantity}) => CartItem(
    product: product,
    size: size,
    quantity: quantity ?? this.quantity,
  );
}
