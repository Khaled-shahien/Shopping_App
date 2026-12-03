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

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'],
      name: json['name'],
      // Firestore returns whole numbers as int, so accept any num.
      price: (json['price'] as num).toDouble(),
      image: json['image'],
      description: json['description'],
      category: json['category'],
    );
  }
}
