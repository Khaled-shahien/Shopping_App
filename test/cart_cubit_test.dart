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

    test('signing in adds it, and the larger quantity counts', () async {
      db.addAccount(
        'mona@example.com',
        bag: [line('tote', quantity: 5), line('cap')],
      );
      await bag.add(bagProduct);
      await bag.add(sneakers, size: '40');
      await signIn('mona@example.com');

      expect(saved('uid-2'), [
        line('tote', quantity: 5),
        line('cap'),
        line('sneakers', size: '40'),
      ]);
      expect(bag.state, unorderedEquals(saved('uid-2')));
      expect(store.values.keys, [contains('usualSizes')]);
    });

    test('it stays on the phone until the account has it', () async {
      await bag.add(bagProduct);
      await users.signIn('sara@example.com', 'secret-1');
      db.offline = true;
      await pumpEventQueue();
      expect(store.values, contains(CartCubit.keyFor('uid-1')));
      expect(bag.state, [line('tote')]);

      // A change in the meantime must not be undone by the old copy.
      bag.setQuantity(bag.state.single, 0).ignore();
      await pumpEventQueue();
      expect(bag.state, isEmpty);

      db.goOnline();
      await pumpEventQueue();
      expect(bag.state, isEmpty);
      expect(saved(), isEmpty);
      expect(store.values, isNot(contains(CartCubit.keyFor('uid-1'))));
    });

    test('it is not lost when the account refuses it', () async {
      await bag.add(bagProduct);
      await users.signIn('sara@example.com', 'secret-1');
      db.error = StateError('refused');
      await pumpEventQueue();
      expect(bag.state, [line('tote')]);
      expect(store.values, isNotEmpty);

      // Neither is it by a change that the account refuses as well.
      expect(await bag.setQuantity(bag.state.single, 2), isFalse);
      await pumpEventQueue();
      expect(bag.state, [line('tote')]);
      await close();
      open();
      await pumpEventQueue();
      expect(bag.state, [line('tote')]);
    });

    test('what the account did not get is not for the next person', () async {
      db.addAccount('mona@example.com');
      await bag.add(bagProduct);
      await users.signIn('sara@example.com', 'secret-1');
      db.error = StateError('refused');
      await pumpEventQueue();
      db.error = null;
      await users.signOut();
      await pumpEventQueue();
      expect(bag.state, isEmpty);

      await signIn('mona@example.com');
      expect(bag.state, isEmpty);
      expect(saved('uid-2'), isEmpty);

      await users.signOut();
      await signIn();
      expect(saved(), [line('tote')]);
    });

    test('as much of it moves as the account can hold', () async {
      db.addAccount(
        'mona@example.com',
        bag: [for (var i = 0; i < 99; i++) line('saved-$i')],
      );
      await bag.addAll([line('tote'), line('cap'), line('saved-3')]);
      await signIn('mona@example.com');

      expect(saved('uid-2'), hasLength(CartCubit.maxLines));
      expect(bag.state, hasLength(101), reason: 'the rest is still here');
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

    test('buying again with a full bag does not empty it', () async {
      await bag.addAll([
        for (var i = 0; i < CartCubit.maxLines; i++) line('p-$i'),
      ]);
      await bag.addAll([line('tote')]);
      await pumpEventQueue();

      expect(bag.state, hasLength(CartCubit.maxLines));
      expect(saved(), hasLength(CartCubit.maxLines));
    });

    test('nothing is overwritten before the saved bag is here', () async {
      await db.changeBag('uid-1', {'tote|': line('tote', quantity: 4)});
      await users.signOut();
      db.documentsWait = true;
      await signIn();
      expect(users.state.isLoading, isTrue);

      await bag.add(bagProduct);
      expect(bag.state, [line('tote')]);
      expect(saved(), [line('tote', quantity: 4)]);

      db.sendDocuments();
      await pumpEventQueue();
      expect(users.state.isLoading, isFalse);
      expect(bag.state, [line('tote', quantity: 4)]);
      expect(saved(), [line('tote', quantity: 4)]);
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
