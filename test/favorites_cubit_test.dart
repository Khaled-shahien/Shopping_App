import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_app/feature/authentication/models/user_model.dart';
import 'package:shopping_app/feature/favorite_screen/cubit/favorites_cubit.dart';

import 'helpers/fake_firebase_database.dart';

void main() {
  late FakeFirebaseDataBase db;
  late FavoritesCubit cubit;
  late UserModel user;
  final jacket = product('Denim Jacket');
  final watch = product('Smart Watch');

  setUp(() async {
    db = FakeFirebaseDataBase();
    user = await db.signUp(name: 'Sara', email: 's@e.com', password: 'secret');
    cubit = FavoritesCubit(db)..load(user);
  });

  tearDown(() => cubit.close());

  test(
    'stores the product id, which is what the favorites tab reads',
    () async {
      expect(await cubit.toggle(jacket), isTrue);

      expect(cubit.isFavorite(jacket), isTrue);
      expect(db.users[user.id]!.favList, ['denim-jacket']);
    },
  );

  test('toggling twice removes the product', () async {
    await cubit.toggle(jacket);
    await cubit.toggle(jacket);

    expect(cubit.isFavorite(jacket), isFalse);
    expect(db.users[user.id]!.favList, isEmpty);
  });

  test('recognizes and cleans up favorites saved by name', () async {
    cubit.load(user.copyWith(favList: ['Denim Jacket', 'Smart Watch']));
    expect(cubit.isFavorite(jacket), isTrue);

    await cubit.toggle(jacket);

    expect(cubit.isFavorite(jacket), isFalse);
    expect(cubit.isFavorite(watch), isTrue);
  });

  test('restores the previous state when saving fails', () async {
    db.error = StateError('offline');

    final result = cubit.toggle(jacket);
    expect(cubit.isFavorite(jacket), isTrue, reason: 'optimistic');

    expect(await result, isFalse);
    expect(cubit.isFavorite(jacket), isFalse);
  });

  test('quick taps on two products save both', () async {
    await Future.wait([cubit.toggle(jacket), cubit.toggle(watch)]);

    expect(db.users[user.id]!.favList, ['denim-jacket', 'smart-watch']);
  });

  test('does nothing without a signed-in user', () async {
    cubit.clear();

    expect(await cubit.toggle(jacket), isFalse);
    expect(cubit.state, isEmpty);
  });
}
