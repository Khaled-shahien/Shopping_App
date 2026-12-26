/// A product in the bag. Its name, picture and price come from the catalog,
/// so that the bag always shows what the shop says today.
class BagLine {
  const BagLine({required this.productId, this.size, this.quantity = 1});

  final String productId;
  final String? size;
  final int quantity;

  static const maxQuantity = 10;

  /// The same product in another size is a separate line.
  static String keyOf(String productId, String? size) =>
      '$productId|${size ?? ''}';

  String get key => keyOf(productId, size);

  BagLine withQuantity(int quantity) => BagLine(
    productId: productId,
    size: size,
    quantity: quantity.clamp(1, maxQuantity),
  );

  Map<String, dynamic> toMap() => {
    'productId': productId,
    if (size != null) 'size': size,
    'quantity': quantity,
  };

  /// Null when [value] does not describe a line.
  static BagLine? tryParse(Object? value) {
    if (value
        case {
          'productId': final String productId,
          'quantity': final num quantity,
        }
        when productId.isNotEmpty && quantity >= 1 && quantity.isFinite) {
      final size = value['size'];
      return BagLine(
        productId: productId,
        size: size is String && size.isNotEmpty ? size : null,
        quantity: quantity.toInt().clamp(1, maxQuantity),
      );
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is BagLine && other.key == key && other.quantity == quantity;

  @override
  int get hashCode => Object.hash(key, quantity);

  @override
  String toString() => '$quantity x $key';
}
