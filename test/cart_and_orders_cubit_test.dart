import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_app/feature/cart/cubit/cart_cubit.dart';
import 'package:shopping_app/feature/orders/cubit/orders_cubit.dart';

import 'helpers/fake_firebase_database.dart';

void main() {
  group('CartCubit', () {
    late CartCubit cart;
    final sneakers = product('Sneakers', price: 79.99, category: 'Shoes');

    setUp(() => cart = CartCubit());
    tearDown(() => cart.close());

    test('merges the same size and separates different sizes', () {
      cart
        ..add(sneakers, size: '40')
        ..add(sneakers, size: '40')
        ..add(sneakers, size: '41');

      expect(cart.state.items.map((i) => (i.size, i.quantity)), [
        ('40', 2),
        ('41', 1),
      ]);
      expect(cart.state.count, 3);
      expect(cart.state.total, closeTo(239.97, 0.001));
    });

    test('caps the quantity', () {
      for (var i = 0; i < CartCubit.maxQuantity + 5; i++) {
        cart.add(sneakers);
      }

      expect(cart.state.count, CartCubit.maxQuantity);
    });

    test('quantity zero removes the line', () {
      cart.add(sneakers);
      cart.setQuantity(cart.state.items.single.key, 0);

      expect(cart.state.isEmpty, isTrue);
      expect(cart.state.total, 0);
    });
  });

  group('OrdersCubit', () {
    test('lists the newest order first', () {
      final cart = CartCubit()..add(product('Bag', price: 20));
      final orders = OrdersCubit(now: () => DateTime(2026, 12, 23));
      addTearDown(cart.close);
      addTearDown(orders.close);

      orders
        ..place(cart.state.items)
        ..place(cart.state.items);

      expect(orders.state.map((o) => o.number), [2, 1]);
      expect(orders.state.first.total, 20);
      expect(orders.state.first.placedAt, DateTime(2026, 12, 23));
    });

    test('rejects an empty order', () {
      final orders = OrdersCubit();
      addTearDown(orders.close);

      expect(() => orders.place([]), throwsArgumentError);
    });
  });
}
