import '../../home_screen/model/product_model.dart';

/// A product as it was when it was ordered. Later changes in the catalog do
/// not change an order.
class OrderLine {
  const OrderLine({required this.product, required this.quantity, this.size});

  final ProductModel product;
  final String? size;
  final int quantity;

  int get totalCents => product.priceCents * quantity;

  Map<String, dynamic> toJson() => {
    'product': product.toJson(),
    if (size != null) 'size': size,
    'quantity': quantity,
  };

  static OrderLine? tryParse(Object? value) {
    if (value
        case {
          'product': final Map<String, dynamic> product,
          'quantity': final int quantity,
        }
        when quantity > 0) {
      final size = value['size'];
      return OrderLine(
        product: ProductModel.fromJson(product),
        size: size is String ? size : null,
        quantity: quantity,
      );
    }
    return null;
  }
}

/// A demonstration order. Nothing is charged or shipped.
class OrderModel {
  const OrderModel({
    required this.number,
    required this.lines,
    required this.placedAt,
  });

  final int number;
  final List<OrderLine> lines;
  final DateTime placedAt;

  int get totalCents => lines.fold(0, (sum, line) => sum + line.totalCents);
  int get count => lines.fold(0, (sum, line) => sum + line.quantity);

  Map<String, dynamic> toJson() => {
    'number': number,
    'placedAt': placedAt.toUtc().toIso8601String(),
    'lines': [for (final line in lines) line.toJson()],
  };

  static OrderModel? tryParse(Object? value) {
    if (value case {
      'number': final int number,
      'placedAt': final String placedAt,
      'lines': final List<dynamic> lines,
    }) {
      final date = DateTime.tryParse(placedAt);
      final parsed = lines.map(OrderLine.tryParse).nonNulls.toList();
      if (date == null || parsed.isEmpty) return null;
      return OrderModel(
        number: number,
        lines: parsed,
        placedAt: date.toLocal(),
      );
    }
    return null;
  }
}
