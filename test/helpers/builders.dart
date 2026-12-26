import 'package:shopping_app/feature/cart/model/bag_line.dart';
import 'package:shopping_app/feature/home_screen/model/product_model.dart';

/// A product whose id is its [name] in lower case with dashes.
ProductModel product(
  String name, {
  int cents = 1000,
  String category = 'Clothes',
  String? description,
}) => ProductModel(
  id: name.toLowerCase().replaceAll(' ', '-'),
  name: name,
  priceCents: cents,
  image: 'https://example.com/$name.png',
  description: description ?? '$name description',
  category: category,
);

BagLine line(String id, {String? size, int quantity = 1}) =>
    BagLine(productId: id, size: size, quantity: quantity);
