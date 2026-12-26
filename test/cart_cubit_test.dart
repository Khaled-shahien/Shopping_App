import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_app/core/storage/json_store.dart';
import 'package:shopping_app/feature/authentication/cubit/logic.dart';
import 'package:shopping_app/feature/cart/cubit/cart_cubit.dart';
import 'package:shopping_app/feature/cart/model/bag_line.dart';

import '../tool/memory_database.dart';
import 'helpers/builders.dart';

void main() {
  final sneakers = product('Sneakers', cents: 7999, category: 'Shoes');
  final bagProduct = product('Tote', category: 'Bags');

  late MemoryDatabase db;
  late MemoryStore store;
  late UserCubit users;
  late CartCubit bag;

  void open() {
    users = UserCubit(db);
    bag = CartCubit(db, store, users);
  }

  Future<void> close() async {
    await bag.close();
    await users.close();
  }

  Future<void> signIn([String email = 'sara@example.com']) async {
    await users.signIn(email, 'secret-1');
    await pumpEventQueue();
  }

  List<BagLine> saved([String id = 'uid-1']) => db.users[id]!.bag;

  setUp(() {
    db = MemoryDatabase()..addAccount('sara@example.com');
    store = MemoryStore();
    open();
  });

  tearDown(close);

  test('merges the same size and separates different sizes', () async {
    await bag.add(sneakers, size: '40');
    await bag.add(sneakers, size: '40');
    await bag.add(sneakers, size: '41');

    expect(bag.state, [
      line('sneakers', size: '40', quantity: 2),
      line('sneakers', size: '41'),
    ]);
    expect(bag.count, 3);
  });

  test('stops at the maximum of a line and of the bag', () async {
    for (var i = 0; i < BagLine.maxQuantity + 5; i++) {
      await bag.add(bagProduct);
    }
    expect(bag.count, BagLine.maxQuantity);

    for (var i = 0; i < CartCubit.maxLines + 5; i++) {
      await bag.add(product('p $i'));
    }
    expect(bag.state, hasLength(CartCubit.maxLines));
    expect(await bag.add(product('one more')), isFalse);
  });

  test('zero removes a line, and undo puts it back', () async {
    await bag.add(bagProduct);
    final removed = bag.state.single;
    await bag.setQuantity(removed, 0);
    expect(bag.state, isEmpty);

    await bag.restore([removed]);
    expect(bag.state, [removed]);
  });

  test('buying again adds to what is there', () async {
    await bag.add(bagProduct);
    await bag.addAll([line('tote', quantity: 3), line('cap')]);

    expect(bag.state, [line('tote', quantity: 4), line('cap')]);
  });

  test('remembers the size per category', () async {
    await bag.add(sneakers, size: '42');

    expect(bag.usualSize(product('Boots', category: 'Shoes')), '42');
    expect(bag.usualSize(product('Shirt')), isNull);
    expect(bag.usualSize(bagProduct), isNull);
  });

  group('without an account', () {
    test('the bag survives a restart', () async {
      await bag.add(sneakers, size: '40');
      await close();
      open();

      expect(bag.state, [line('sneakers', size: '40')]);
    });

    test('signing in adds it, and this phone wins', () async {
      db.addAccount(
        'mona@example.com',
        bag: [line('tote', quantity: 5), line('cap')],
      );
      await bag.add(bagProduct);
      await bag.add(sneakers, size: '40');
      await signIn('mona@example.com');

      expect(saved('uid-2'), [
        line('tote'),
        line('cap'),
        line('sneakers', size: '40'),
      ]);
      expect(bag.state, unorderedEquals(saved('uid-2')));
      expect(store.values.keys, isNot(contains(CartCubit.storageKey)));
    });

    test('it stays on the phone until the account has it', () async {
      await bag.add(bagProduct);
      await users.signIn('sara@example.com', 'secret-1');
      db.offline = true;
      await pumpEventQueue();
      expect(store.values, contains(CartCubit.storageKey));
      expect(bag.state, [line('tote')]);

      // A change in the meantime must not be undone by the old copy.
      bag.setQuantity(bag.state.single, 0).ignore();
      await pumpEventQueue();
      expect(bag.state, isEmpty);

      db.goOnline();
      await pumpEventQueue();
      expect(bag.state, isEmpty);
      expect(saved(), isEmpty);
      expect(store.values, isNot(contains(CartCubit.storageKey)));
    });

    test('it is not lost when the account refuses it', () async {
      await bag.add(bagProduct);
      await users.signIn('sara@example.com', 'secret-1');
      db.error = StateError('refused');
      await pumpEventQueue();
      expect(bag.state, [line('tote')]);
      expect(store.values, contains(CartCubit.storageKey));
    });
  });

  group('with an account', () {
    setUp(signIn);

    test('writes only the line that changed', () async {
      await bag.add(bagProduct);
      // Another phone adds something in the meantime.
      await db.changeBag('uid-1', {'cap|': line('cap')});
      await bag.setQuantity(bag.state.first, 3);

      expect(saved(), [line('tote', quantity: 3), line('cap')]);
    });

    test('goes back when the account refuses the change', () async {
      db.error = StateError('refused');
      final result = bag.add(bagProduct);
      expect(bag.count, 1, reason: 'at once');

      expect(await result, isFalse);
      expect(bag.state, isEmpty);
    });

    test('signing out hides it and forgets the sizes', () async {
      await bag.add(sneakers, size: '42');
      await users.signOut();
      await pumpEventQueue();

      expect(bag.state, isEmpty);
      expect(bag.usualSize(sneakers), isNull);
      expect(saved(), hasLength(1));
    });
  });
}
