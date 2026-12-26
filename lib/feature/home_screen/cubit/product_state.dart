part of 'product_cubit.dart';

enum CatalogStatus { loading, ready, failure }

class ProductState {
  ProductState({
    this.status = CatalogStatus.loading,
    this.products = const [],
    this.filter = const ProductFilter(),
    this.error,
    this.offline = false,
  });

  final CatalogStatus status;

  /// The whole catalog.
  final List<ProductModel> products;
  final ProductFilter filter;

  /// What to tell the shopper when [status] is a failure.
  final String? error;

  /// True while the copy on this phone is shown and the server is out of
  /// reach.
  final bool offline;

  /// What the filter leaves, in its order.
  late final List<ProductModel> visible = filter.apply(products);

  late final Map<String, ProductModel> byId = {
    for (final product in products) product.id: product,
  };

  static const _usualOrder = ['Clothes', 'Shoes', 'Watches', 'Bags'];

  /// The categories that have products, the well-known ones first.
  late final List<String> categories = () {
    final found = {
      for (final product in products)
        if (product.category.isNotEmpty) product.category,
    };
    return [
      ..._usualOrder.where(found.contains),
      ...found.difference(_usualOrder.toSet()).toList()..sort(),
    ];
  }();

  int get highestCents => products.fold(
    0,
    (max, product) => product.priceCents > max ? product.priceCents : max,
  );

  /// Up to [count] other products like [product].
  List<ProductModel> similarTo(ProductModel product, {int count = 8}) => [
    for (final other in products)
      if (other.id != product.id && other.category == product.category) other,
  ].take(count).toList();

  ProductState copyWith({
    CatalogStatus? status,
    List<ProductModel>? products,
    ProductFilter? filter,
    String? error,
    bool? offline,
  }) => ProductState(
    status: status ?? this.status,
    products: products ?? this.products,
    filter: filter ?? this.filter,
    error: error ?? this.error,
    offline: offline ?? this.offline,
  );
}
