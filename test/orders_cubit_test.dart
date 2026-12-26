import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_app/core/storage/json_store.dart';
import 'package:shopping_app/feature/authentication/cubit/logic.dart';
import 'package:shopping_app/feature/orders/cubit/orders_cubit.dart';
import 'package:shopping_app/feature/orders/model/order_model.dart';

import '../tool/memory_database.dart';
import 'helpers/builders.dart';

void main() {
  final lines = [OrderLine(product: product('Bag', cents: 2000), quantity: 1)];
  late MemoryDatabase db;
  late MemoryStore store;
  late UserCubit users;
  late OrdersCubit orders;
  var day = 1;

  void open() {
    users = UserCubit(db);
    orders = OrdersCubit(store, users, now: () => DateTime(2026, 12, day++));
  }

  Future<void> close() async {
    await orders.close();
    await users.close();
  }

  setUp(() {
    db = MemoryDatabase()
      ..addAccount('sara@example.com')
      ..addAccount('mona@example.com');
    store = MemoryStore();
    day = 1;
    open();
  });

  tearDown(close);

  Future<void> signIn(String email) async {
    await users.signIn(email, 'secret-1');
    await pumpEventQueue();
  }

  Future<void> signOut() async {
    await users.signOut();
    await pumpEventQueue();
  }

  List<int> numbers() => [for (final order in orders.state) order.number];

  test('lists the newest order first, also after a restart', () async {
    orders
      ..place(lines)
      ..place(lines);
    expect(numbers(), [2, 1]);

    await close();
    open();
    expect(numbers(), [2, 1]);
    expect(orders.state.first.totalCents, 2000);
    expect(orders.state.first.placedAt, DateTime(2026, 12, 2));
    expect(orders.place(lines).number, 3);
  });

  test('refuses an empty order', () {
    expect(() => orders.place([]), throwsArgumentError);
  });

  test('every account sees only its own orders', () async {
    await signIn('sara@example.com');
    orders.place(lines);
    await signOut();
    expect(orders.state, isEmpty);

    await signIn('mona@example.com');
    expect(orders.state, isEmpty);
    orders.place(lines);
    expect(numbers(), [2]);
    await signOut();

    await signIn('sara@example.com');
    expect(numbers(), [1]);
  });

  test('orders from before the sign-in go with it', () async {
    await signIn('sara@example.com');
    orders.place(lines);
    await signOut();
    orders.place(lines);
    await signIn('sara@example.com');

    expect(numbers(), [2, 1]);
    await signOut();
    expect(orders.state, isEmpty);
  });

  test('a deleted account leaves no orders behind', () async {
    await signIn('sara@example.com');
    orders.place(lines);
    await signOut();
    await orders.forget('uid-1');
    await signIn('sara@example.com');

    expect(orders.state, isEmpty);
  });

  test('a damaged order does not hide the others', () async {
    orders
      ..place(lines)
      ..place(lines);
    final key = OrdersCubit.keyFor(null);
    store.values[key] = store.values[key]!.replaceFirst('"number":2', '"n":2');
    await close();
    open();

    expect(numbers(), [1]);
  });
}
