import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_app/feature/home_screen/cubit/product_cubit.dart';
import 'package:shopping_app/feature/home_screen/model/product_model.dart';

import 'helpers/fake_firebase_database.dart';

List<String> names(ProductState state) =>
    (state as ProductSuccess).products.map((p) => p.name).toList();

void main() {
  final catalog = [
    product('Casual T-Shirt', price: 29.99, category: 'Clothes'),
    product('Denim Jacket', price: 59.99, category: 'Clothes'),
    product('Running Sneakers', price: 79.99, category: 'Shoes'),
    product('Smart Watch', price: 199.99, category: 'Watches'),
  ];

  late FakeFirebaseDataBase db;
  late ProductCubit cubit;

  setUp(() {
    db = FakeFirebaseDataBase(products: catalog);
    cubit = ProductCubit(firebaseDataBase: db);
  });

  tearDown(() => cubit.close());

  test('starts in the initial state', () {
    expect(cubit.state, isA<ProductInitial>());
  });

  test('getProducts emits loading then success with every product', () async {
    final states = <ProductState>[];
    final sub = cubit.stream.listen(states.add);

    await cubit.getProducts();
    await Future<void>.delayed(Duration.zero);
    await sub.cancel();

    expect(states, [isA<ProductLoading>(), isA<ProductSuccess>()]);
    expect(names(states.last), hasLength(4));
    expect(cubit.products, catalog);
  });

  test('getProducts emits an error when the database fails', () async {
    db.error = StateError('offline');
    final states = <ProductState>[];
    final sub = cubit.stream.listen(states.add);

    await cubit.getProducts();
    await Future<void>.delayed(Duration.zero);
    await sub.cancel();

    expect(states.first, isA<ProductLoading>());
    expect(states.last, isA<ProductError>());
    final message = (states.last as ProductError).error;
    expect(message, contains('Please try again'));
    expect(message, isNot(contains('offline')), reason: 'raw error text');
  });

  group('after loading', () {
    setUp(() => cubit.getProducts());

    test('filterProductsByType keeps one category', () {
      cubit.filterProductsByType('Clothes');

      expect(names(cubit.state), ['Casual T-Shirt', 'Denim Jacket']);
      expect(cubit.filteredProducts, hasLength(2));
    });

    test('filterProductsByType returns an empty list for unknown types', () {
      cubit.filterProductsByType('Bags');

      expect(names(cubit.state), isEmpty);
    });

    test('searchProducts matches names case-insensitively', () {
      cubit.searchProducts('sNEAK');

      expect(names(cubit.state), ['Running Sneakers']);
    });

    test('an empty search restores the full list', () {
      cubit.searchProducts('watch');
      cubit.searchProducts('');

      expect(names(cubit.state), hasLength(4));
    });

    test('filterProducts with All and no price keeps everything', () {
      cubit.filterProducts(category: 'All');

      expect(names(cubit.state), hasLength(4));
    });

    test('filterProducts combines category and maximum price', () {
      cubit.filterProducts(category: 'Clothes', maxPrice: 30);

      expect(names(cubit.state), ['Casual T-Shirt']);
    });

    test('filterProducts with only a maximum price includes the limit', () {
      cubit.filterProducts(maxPrice: 79.99);

      expect(names(cubit.state), [
        'Casual T-Shirt',
        'Denim Jacket',
        'Running Sneakers',
      ]);
    });
  });

  group('combined filters', () {
    setUp(() => cubit.getProducts());

    test('search keeps the selected category', () {
      cubit.filterProductsByType('Clothes');
      cubit.searchProducts('s');

      expect(names(cubit.state), ['Casual T-Shirt']);

      cubit.searchProducts('');
      expect(names(cubit.state), ['Casual T-Shirt', 'Denim Jacket']);
    });

    test('a refresh keeps the active filters', () async {
      cubit.filterProducts(category: 'Clothes', maxPrice: 30);
      await cubit.getProducts();

      expect(names(cubit.state), ['Casual T-Shirt']);
    });

    test('clearFilters restores the catalog', () {
      cubit.filterProducts(category: 'Shoes', maxPrice: 1);
      expect(cubit.hasFilters, isTrue);

      cubit.clearFilters();

      expect(cubit.hasFilters, isFalse);
      expect(names(cubit.state), hasLength(4));
    });

    test('highestPrice follows the catalog', () {
      expect(cubit.highestPrice, 199.99);
    });
  });

  test('filters never modify the loaded catalog', () async {
    await cubit.getProducts();

    cubit.filterProducts(category: 'Shoes');
    cubit.searchProducts('jacket');

    expect(cubit.products, hasLength(4));
    expect(cubit.products, isA<List<ProductModel>>());
  });
}
