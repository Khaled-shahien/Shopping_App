import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_app/core/utils/formatters.dart';
import 'package:shopping_app/core/widget/user_avatar.dart';
import 'package:shopping_app/feature/authentication/models/user_model.dart';
import 'package:shopping_app/feature/cart/model/bag_line.dart';
import 'package:shopping_app/feature/home_screen/model/product_model.dart';
import 'package:shopping_app/feature/orders/model/order_model.dart';

import '../tool/demo_catalog.dart';
import 'helpers/builders.dart';

void main() {
  test('avatar initials use at most two words of the name', () {
    expect(UserAvatar.initialsOf('  mona  ali hassan '), 'MA');
    expect(UserAvatar.initialsOf('Sara'), 'S');
    expect(UserAvatar.initialsOf('   '), '');
  });

  group('formatters', () {
    test('prices show cents and groups of three digits', () {
      expect(formatPrice(5), r'$0.05');
      expect(formatPrice(5999), r'$59.99');
      expect(formatPrice(123456700), r'$1,234,567.00');
      expect(formatShortPrice(6000), r'$60');
      expect(formatShortPrice(5999), r'$59.99');
    });

    test('counts use the right form of the noun', () {
      expect(countOf(1, 'item'), '1 item');
      expect(countOf(0, 'item'), '0 items');
    });

    test('email, password and name are checked before they are sent', () {
      expect(validateEmail(' sara@example.com '), isNull);
      expect(validateEmail('sara@example'), isNotNull);
      expect(validateEmail(null), 'Please enter your email');
      expect(validatePassword('12345'), contains('at least 6'));
      expect(validatePassword('123456'), isNull);
      expect(validateName('  '), isNotNull);
      expect(validateName('x' * 101), isNotNull);
      expect(validateName('Sara'), isNull);
    });
  });

  group('ProductModel', () {
    test('keeps every field through the shape of the document', () {
      final original = product('Denim Jacket', cents: 5999);
      final copy = ProductModel.fromJson(original.toJson());

      expect(copy.toJson(), original.toJson());
      expect(copy.priceCents, 5999);
    });

    test('turns every price of the catalog into exact cents', () {
      // 0.1 + 0.2 and 19.99 * 100 are not exact as doubles.
      for (final (price, cents) in [
        (19.99, 1999),
        (120, 12000),
        (0.29, 29),
        (1.005, 100),
        ('35.50', 3550),
      ]) {
        expect(ProductModel.fromJson({'price': price}).priceCents, cents);
      }
      for (final product in demoCatalog) {
        expect(
          ProductModel.fromJson(product.toJson()).priceCents,
          product.priceCents,
        );
      }
    });

    test('an incomplete document cannot stop the catalog', () {
      for (final json in [
        <String, dynamic>{},
        {'id': 7, 'name': null, 'price': 'free', 'category': <String>[]},
        {'price': double.nan},
        {'price': -4},
      ]) {
        final product = ProductModel.fromJson(json);
        expect(product.priceCents, 0);
        expect(product.name, '');
        expect(product.sizes, isEmpty);
      }
    });
  });

  group('UserModel', () {
    const account = UserModel(id: 'u1', name: 'Sara', email: 's@e.com');

    test('reads a document of version 1.0.0, without its password', () {
      final user = UserModel.fromMap(account, {
        'id': 'u1',
        'name': 'Sara Ali',
        'email': 'old@e.com',
        'password': 'legacy-plaintext',
        'favList': ['p1', 'Denim Jacket'],
      });

      expect(user.name, 'Sara Ali');
      expect(user.email, 's@e.com', reason: 'the sign-in knows it better');
      expect(user.favorites, {'p1', 'Denim Jacket'});
      expect(user.bag, isEmpty);
    });

    test('ignores fields of the wrong type', () {
      final user = UserModel.fromMap(account, {
        'name': 12,
        'favList': ['p1', 3, null],
        'bag': {
          'a|M': {'productId': 'a', 'size': 'M', 'quantity': 2},
          'b|': {'productId': 'b', 'quantity': 0},
          'c|': 'c',
          'd|': {'quantity': 1},
        },
      });

      expect(user.name, 'Sara');
      expect(user.favorites, {'p1'});
      expect(user.bag, [line('a', size: 'M', quantity: 2)]);
      expect(UserModel.fromMap(account, {'bag': 1, 'favList': 'x'}).bag, []);
    });
  });

  group('BagLine', () {
    test('comes back the same', () {
      for (final original in [line('a', size: 'M', quantity: 3), line('b')]) {
        expect(BagLine.tryParse(original.toMap()), original);
      }
    });

    test('keeps the quantity between one and the maximum', () {
      expect(line('a').withQuantity(0).quantity, 1);
      expect(line('a').withQuantity(99).quantity, BagLine.maxQuantity);
      expect(
        BagLine.tryParse({'productId': 'a', 'quantity': 1e9})!.quantity,
        BagLine.maxQuantity,
      );
    });
  });

  group('OrderModel', () {
    final order = OrderModel(
      number: 3,
      placedAt: DateTime(2026, 12, 23, 21, 5),
      lines: [
        OrderLine(product: product('Bag', cents: 1999), quantity: 3),
        OrderLine(product: product('Shirt'), quantity: 1, size: 'M'),
      ],
    );

    test('adds up in cents', () {
      expect(order.totalCents, 6997);
      expect(order.count, 4);
    });

    test('comes back the same from the storage', () {
      final copy = OrderModel.tryParse(jsonDecode(jsonEncode(order.toJson())))!;

      expect(copy.toJson(), order.toJson());
      expect(copy.placedAt, order.placedAt);
      expect(copy.lines.last.size, 'M');
    });

    test('a damaged order is left out', () {
      expect(OrderModel.tryParse('x'), isNull);
      expect(OrderModel.tryParse({...order.toJson(), 'lines': []}), isNull);
      expect(
        OrderModel.tryParse({...order.toJson(), 'placedAt': 'soon'}),
        isNull,
      );
    });
  });
}
