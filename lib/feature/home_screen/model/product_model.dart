/// One product of the catalog, stored in Firestore under `products/{id}`.
class ProductModel {
  const ProductModel({
    required this.id,
    required this.name,
    required this.priceCents,
    required this.image,
    required this.description,
    required this.category,
  });

  /// Missing or malformed fields get a safe value, so that one incomplete
  /// document cannot stop the whole catalog from loading.
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    String text(String key) => switch (json[key]) {
      final String value => value.trim(),
      _ => '',
    };
    final price = switch (json['price']) {
      final num value => value,
      final String value => num.tryParse(value) ?? 0,
      _ => 0,
    };
    return ProductModel(
      id: text('id'),
      name: text('name'),
      priceCents: price.isFinite && price > 0 ? (price * 100).round() : 0,
      image: text('image'),
      description: text('description'),
      category: text('category'),
    );
  }

  final String id;
  final String name;

  /// Firestore holds the price as a number of dollars. The app counts in
  /// cents, so that sums are exact.
  final int priceCents;
  final String image;
  final String description;
  final String category;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'price': priceCents / 100,
    'image': image,
    'description': description,
    'category': category,
  };

  /// Sizes offered for this product's category; empty when it has none.
  List<String> get sizes => switch (category) {
    'Shoes' => const ['40', '41', '42', '43', '44'],
    'Clothes' => const ['S', 'M', 'L', 'XL'],
    _ => const [],
  };
}
