import 'package:shopping_app/core/widget/user_avatar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_app/feature/authentication/models/user_model.dart';
import 'package:shopping_app/feature/home_screen/model/product_model.dart';

void main() {
  test('avatar initials use at most two words of the name', () {
    expect(UserAvatar.initialsOf('  mona  ali hassan '), 'MA');
    expect(UserAvatar.initialsOf('Sara'), 'S');
    expect(UserAvatar.initialsOf('   '), '');
  });

  group('ProductModel', () {
    test('round-trips through JSON', () {
      final original = ProductModel(
        id: 'p1',
        name: 'Denim Jacket',
        price: 59.99,
        image: 'https://example.com/jacket.png',
        description: 'Stylish denim jacket.',
        category: 'Clothes',
      );

      final copy = ProductModel.fromJson(original.toJson());

      expect(copy.id, 'p1');
      expect(copy.name, 'Denim Jacket');
      expect(copy.price, 59.99);
      expect(copy.image, original.image);
      expect(copy.description, original.description);
      expect(copy.category, 'Clothes');
    });

    test('accepts a whole-number price stored as int by Firestore', () {
      final model = ProductModel.fromJson({
        'id': 'w1',
        'name': 'Classic Leather Watch',
        'price': 120,
        'image': 'https://example.com/watch.png',
        'description': 'Elegant watch.',
        'category': 'Watches',
      });

      expect(model.price, 120.0);
      expect(model.price, isA<double>());
    });
  });

  group('UserModel', () {
    test('never writes a password to the Firestore document', () {
      final user = UserModel(
        id: 'u1',
        name: 'Sara',
        email: 'sara@example.com',
        favList: ['p1'],
      );

      expect(user.toMap(), {
        'id': 'u1',
        'name': 'Sara',
        'email': 'sara@example.com',
        'favList': ['p1'],
      });
      expect(user.toMap().containsKey('password'), isFalse);
    });

    test('ignores the legacy password field written by older versions', () {
      final user = UserModel.fromMap({
        'id': 'u1',
        'name': 'Sara',
        'email': 'sara@example.com',
        'password': 'legacy-plaintext',
        'favList': ['p1', 'p2'],
      });

      expect(user.toMap().containsKey('password'), isFalse);
      expect(user.favList, ['p1', 'p2']);
    });

    test('fills safe defaults for missing fields', () {
      final user = UserModel.fromMap({});

      expect(user.id, '');
      expect(user.name, '');
      expect(user.email, '');
      expect(user.favList, isEmpty);
    });

    test('copyWith replaces only the favorites', () {
      final user = UserModel(
        id: 'u1',
        name: 'Sara',
        email: 'sara@example.com',
        favList: [],
      );

      final updated = user.copyWith(favList: ['p3']);

      expect(updated.favList, ['p3']);
      expect(updated.id, 'u1');
      expect(updated.email, 'sara@example.com');
      expect(user.favList, isEmpty);
    });
  });
}
