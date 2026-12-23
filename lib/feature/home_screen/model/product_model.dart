class ProductModel {
  String? id;
  final String name;
  final double price;
  final String image;
  final String description;
  final String category;

  ProductModel({
    this.id,
    required this.name,
    required this.price,
    required this.image,
    required this.description,
    required this.category,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'image': image,
      'description': description,
      'category': category,
    };
  }

  /// Missing or malformed text fields become empty strings so one incomplete
  /// document cannot stop the whole catalog from loading.
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as String?,
      name: json['name'] as String? ?? '',
      // Firestore returns whole numbers as int, so accept any num.
      price: (json['price'] as num?)?.toDouble() ?? 0,
      image: json['image'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? '',
    );
  }

  /// Stable key for favorites and cart lines.
  String get key => id ?? name;

  /// Sizes offered for this product's category; empty when it has none.
  List<String> get sizes => switch (category) {
    'Shoes' => const ['40', '41', '42', '43', '44'],
    'Clothes' => const ['S', 'M', 'L', 'XL'],
    _ => const [],
  };
}
