import 'product_model.dart';

enum ProductSort {
  featured('Featured'),
  priceUp('Price: low to high'),
  priceDown('Price: high to low'),
  name('Name');

  const ProductSort(this.label);

  final String label;
}

/// What to show of the catalog. Search, category, price and order work
/// together, so changing one keeps the others.
class ProductFilter {
  const ProductFilter({
    this.query = '',
    this.category,
    this.minCents,
    this.maxCents,
    this.sort = ProductSort.featured,
  });

  final String query;

  /// Null for every category.
  final String? category;
  final int? minCents;
  final int? maxCents;
  final ProductSort sort;

  bool get hasPrice => minCents != null || maxCents != null;

  /// True when some products may be hidden.
  bool get hidesProducts => query.isNotEmpty || category != null || hasPrice;

  bool get isDefault => !hidesProducts && sort == ProductSort.featured;

  ProductFilter withQuery(String query) => ProductFilter(
    query: query.trim(),
    category: category,
    minCents: minCents,
    maxCents: maxCents,
    sort: sort,
  );

  ProductFilter withCategory(String? category) => ProductFilter(
    query: query,
    category: category,
    minCents: minCents,
    maxCents: maxCents,
    sort: sort,
  );

  ProductFilter withPrice(int? minCents, int? maxCents) => ProductFilter(
    query: query,
    category: category,
    minCents: minCents,
    maxCents: maxCents,
    sort: sort,
  );

  ProductFilter withSort(ProductSort sort) => ProductFilter(
    query: query,
    category: category,
    minCents: minCents,
    maxCents: maxCents,
    sort: sort,
  );

  bool _matches(ProductModel product, List<String> words) {
    if (category != null && product.category != category) return false;
    if (product.priceCents < (minCents ?? 0)) return false;
    if (maxCents case final max? when product.priceCents > max) return false;
    final text = '${product.name} ${product.category} ${product.description}'
        .toLowerCase();
    return words.every(text.contains);
  }

  List<ProductModel> apply(List<ProductModel> products) {
    final words = query
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();
    final shown = [
      for (final product in products)
        if (_matches(product, words)) product,
    ];
    switch (sort) {
      case ProductSort.featured:
        break;
      case ProductSort.priceUp:
        shown.sort((a, b) => a.priceCents.compareTo(b.priceCents));
      case ProductSort.priceDown:
        shown.sort((a, b) => b.priceCents.compareTo(a.priceCents));
      case ProductSort.name:
        shown.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
    }
    return shown;
  }
}
