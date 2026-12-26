import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_app/core/storage/json_store.dart';
import 'package:shopping_app/feature/authentication/cubit/logic.dart';
import 'package:shopping_app/feature/favorite_screen/cubit/favorites_cubit.dart';

import '../tool/memory_database.dart';
import 'helpers/builders.dart';

void main() {
  final jacket = product('Denim Jacket');
  final watch = product('Smart Watch');

  late MemoryDatabase db;
  late MemoryStore store;
  late UserCubit users;
  late FavoritesCubit favorites;

  void open() {
    users = UserCubit(db);
    favorites = FavoritesCubit(db, store, users);
  }

  Future<void> close() async {
    await favorites.close();
    await users.close();
  }

  Future<void> signIn() async {
    await users.signIn('sara@example.com', 'secret-1');
    await pumpEventQueue();
  }

  Set<String> saved() => db.users['uid-1']!.favorites;

  setUp(() {
    db = MemoryDatabase()..addAccount('sara@example.com');
    store = MemoryStore();
    open();
  });

  tearDown(close);

  group('without an account', () {
    test('favorites survive a restart', () async {
      expect(await favorites.toggle(jacket), isTrue);
      expect(favorites.isFavorite(jacket), isTrue);

      await close();
      open();
      expect(favorites.isFavorite(jacket), isTrue);

      await favorites.toggle(jacket);
      expect(favorites.state, isEmpty);
      expect(store.values, isEmpty);
    });

    test('signing in adds them to those of the account', () async {
      db.addAccount('mona@example.com', favorites: {'other'});
      await favorites.toggle(jacket);
      await users.signIn('mona@example.com', 'secret-1');
      await pumpEventQueue();

      expect(favorites.state, {'other', 'denim-jacket'});
      expect(db.users['uid-2']!.favorites, {'other', 'denim-jacket'});
      expect(store.values, isEmpty);
    });

    test('they stay on the phone until the account has them', () async {
      await favorites.toggle(jacket);
      await users.signIn('sara@example.com', 'secret-1');
      db.offline = true;
      await pumpEventQueue();
      expect(favorites.state, {'denim-jacket'});
      expect(store.values, isNotEmpty);

      db.goOnline();
      await pumpEventQueue();
      expect(saved(), {'denim-jacket'});
      expect(store.values, isEmpty);
    });

    test('they are tried again at the next start after a failure', () async {
      await favorites.toggle(jacket);
      await users.signIn('sara@example.com', 'secret-1');
      db.error = StateError('refused');
      await pumpEventQueue();
      expect(saved(), isEmpty);
      expect(favorites.isFavorite(jacket), isTrue);

      db.error = null;
      await close();
      open();
      await pumpEventQueue();
      expect(saved(), {'denim-jacket'});
      expect(store.values, isEmpty);
    });
  });

  test('what the account did not get is not for the next person', () async {
    db.addAccount('mona@example.com');
    await favorites.toggle(jacket);
    await users.signIn('sara@example.com', 'secret-1');
    db.error = StateError('refused');
    await pumpEventQueue();
    db.error = null;
    await users.signOut();
    await pumpEventQueue();
    expect(favorites.state, isEmpty);

    await users.signIn('mona@example.com', 'secret-1');
    await pumpEventQueue();
    expect(favorites.state, isEmpty);

    await users.signOut();
    await signIn();
    expect(saved(), {'denim-jacket'});
  });

  group('with an account', () {
    setUp(signIn);

    test('stores and removes the product id', () async {
      expect(await favorites.toggle(jacket), isTrue);
      expect(saved(), {'denim-jacket'});

      await favorites.toggle(jacket);
      expect(saved(), isEmpty);
    });

    test('quick taps on two products save both', () async {
      await Future.wait([favorites.toggle(jacket), favorites.toggle(watch)]);

      expect(saved(), {'denim-jacket', 'smart-watch'});
    });

    test('goes back when the account refuses the change', () async {
      db.error = StateError('refused');
      final result = favorites.toggle(jacket);
      expect(favorites.isFavorite(jacket), isTrue, reason: 'at once');

      expect(await result, isFalse);
      expect(favorites.isFavorite(jacket), isFalse);
    });

    test('two changes without a connection both arrive later', () async {
      db.offline = true;
      favorites.toggle(jacket).ignore();
      favorites.toggle(watch).ignore();
      await pumpEventQueue();

      expect(favorites.state, {'denim-jacket', 'smart-watch'});
      db.goOnline();
      expect(saved(), {'denim-jacket', 'smart-watch'});
    });

    test('signing out hides them from the next person', () async {
      await favorites.toggle(jacket);
      await users.signOut();
      await pumpEventQueue();

      expect(favorites.state, isEmpty);
      expect(saved(), {'denim-jacket'});
    });
  });

  test('favorites that version 1.0.0 saved by name still work', () async {
    db.addAccount(
      'old@example.com',
      favorites: {'Denim Jacket', 'Smart Watch'},
    );
    await users.signIn('old@example.com', 'secret-1');
    await pumpEventQueue();
    expect(favorites.isFavorite(jacket), isTrue);

    await favorites.toggle(jacket);
    expect(favorites.isFavorite(jacket), isFalse);
    expect(db.users['uid-2']!.favorites, {'Smart Watch'});
  });
}
