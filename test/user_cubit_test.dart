import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_app/core/firebase/firebase_db.dart';
import 'package:shopping_app/feature/authentication/cubit/logic.dart';

import '../tool/memory_database.dart';

void main() {
  late MemoryDatabase db;
  late UserCubit users;

  setUp(() {
    db = MemoryDatabase()..addAccount('sara@example.com', favorites: {'p1'});
    users = UserCubit(db);
  });

  tearDown(() => users.close());

  test('starts without an account', () {
    expect(users.state.user, isNull);
    expect(users.state.busy, isFalse);
  });

  test('sign-up signs in with the new name', () async {
    expect(await users.signUp('Mona', 'mona@example.com', 'secret-1'), isNull);
    await pumpEventQueue();

    expect(users.state.user!.name, 'Mona');
    expect(users.state.busy, isFalse);
  });

  test('sign-in brings what the account keeps', () async {
    expect(await users.signIn('sara@example.com', 'secret-1'), isNull);
    await pumpEventQueue();

    expect(users.state.user!.favorites, {'p1'});
  });

  testWidgets('asks for the document again after an error', (tester) async {
    db.documentError = StateError('refused');
    final fresh = UserCubit(db);
    await fresh.signIn('sara@example.com', 'secret-1');
    await tester.pump();
    expect(fresh.state.isLoading, isTrue);
    expect(await fresh.changeName('Mona'), contains('Check your internet'));

    db.documentError = null;
    await tester.pump(retryAfter);
    await tester.pump();
    expect(fresh.state.isLoading, isFalse);
    expect(fresh.state.user!.favorites, {'p1'});
    await fresh.close();
  });

  test('a failure becomes a message and changes nothing', () async {
    expect(
      await users.signIn('sara@example.com', 'nope'),
      'The email or password is incorrect.',
    );
    expect(
      await users.signUp('Sara', 'sara@example.com', 'secret-1'),
      'An account with this email already exists.',
    );
    db.error = FirebaseException(plugin: 'auth', code: 'too-many-requests');
    expect(
      await users.sendPasswordReset('sara@example.com'),
      contains('Too many attempts'),
    );
    expect(users.state.user, isNull);
    expect(users.state.busy, isFalse);
  });

  test('is busy during a request and takes no second one', () async {
    final first = users.signIn('sara@example.com', 'secret-1');
    expect(users.state.busy, isTrue);
    await users.signIn('sara@example.com', 'secret-1');
    await first;

    expect(db.calls, ['signIn']);
  });

  test('a restart without a connection keeps the account', () async {
    await users.signIn('sara@example.com', 'secret-1');
    await users.close();
    db.offline = true;

    users = UserCubit(db);
    expect(users.state.user!.email, 'sara@example.com');
    await pumpEventQueue();
    expect(users.state.user!.favorites, {'p1'});
  });

  test('a new name shows at once, also without a connection', () async {
    await users.signIn('sara@example.com', 'secret-1');
    await pumpEventQueue();
    db.offline = true;
    users.changeName('Sara Ali').ignore();
    await pumpEventQueue();

    expect(users.state.user!.name, 'Sara Ali');
  });

  test('signing out forgets the account', () async {
    await users.signIn('sara@example.com', 'secret-1');
    expect(await users.signOut(), isNull);
    await pumpEventQueue();

    expect(users.state.user, isNull);
  });

  test('deleting the account needs the password', () async {
    await users.signIn('sara@example.com', 'secret-1');
    expect(
      await users.deleteAccount('nope'),
      'The email or password is incorrect.',
    );
    expect(db.users, hasLength(1));

    expect(await users.deleteAccount('secret-1'), isNull);
    await pumpEventQueue();
    expect(db.users, isEmpty);
    expect(users.state.user, isNull);
  });

  test('closing during a request is safe', () async {
    final request = users.signIn('sara@example.com', 'secret-1');
    await users.close();

    expect(await request, isNull);
  });
}
