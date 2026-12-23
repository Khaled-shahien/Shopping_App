import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_app/feature/authentication/cubit/logic.dart';
import 'package:shopping_app/feature/authentication/cubit/states.dart';

import 'helpers/fake_firebase_database.dart';

Future<List<UserState>> record(
  UserCubit cubit,
  Future<void> Function() action,
) async {
  final states = <UserState>[];
  final sub = cubit.stream.listen(states.add);
  await action();
  await Future<void>.delayed(Duration.zero);
  await sub.cancel();
  return states;
}

void main() {
  late FakeFirebaseDataBase db;
  late UserCubit cubit;

  setUp(() {
    db = FakeFirebaseDataBase();
    cubit = UserCubit(db);
  });

  tearDown(() => cubit.close());

  test('starts in the initial state', () {
    expect(cubit.state, isA<UserInitial>());
  });

  test('signUp emits loading then the new user', () async {
    final states = await record(
      cubit,
      () => cubit.signUp('Sara', 'sara@example.com', 'secret-1'),
    );

    expect(states, [isA<UserLoading>(), isA<UserSuccess>()]);
    final user = (states.last as UserSuccess).user;
    expect(user.name, 'Sara');
    expect(user.email, 'sara@example.com');
    expect(user.favList, isEmpty);
    expect(user.toMap().containsKey('password'), isFalse);
  });

  test('signUp reports a failure as an error state', () async {
    db.error = FirebaseException(plugin: 'auth', code: 'email-already-in-use');

    final states = await record(
      cubit,
      () => cubit.signUp('Sara', 'sara@example.com', 'secret-1'),
    );

    expect(states.last, isA<UserError>());
    expect(
      (states.last as UserError).message,
      'An account with this email already exists.',
    );
  });

  test('signIn succeeds with the right password', () async {
    await cubit.signUp('Sara', 'sara@example.com', 'secret-1');

    final states = await record(
      cubit,
      () => cubit.signIn('sara@example.com', 'secret-1'),
    );

    expect(states, [isA<UserLoading>(), isA<UserSuccess>()]);
    expect((states.last as UserSuccess).user.email, 'sara@example.com');
  });

  test('signIn emits an error with the wrong password', () async {
    await cubit.signUp('Sara', 'sara@example.com', 'secret-1');

    final states = await record(
      cubit,
      () => cubit.signIn('sara@example.com', 'nope'),
    );

    expect(
      (states.last as UserError).message,
      'The email or password is incorrect.',
    );
  });

  test('updateFavList stores and emits the new favorites', () async {
    await cubit.signUp('Sara', 'sara@example.com', 'secret-1');
    final user = (cubit.state as UserSuccess).user;

    final states = await record(
      cubit,
      () => cubit.updateFavList(user, ['p1', 'p2']),
    );

    expect(states, [isA<UserLoading>(), isA<UserSuccess>()]);
    final updated = (states.last as UserSuccess).user;
    expect(updated.favList, ['p1', 'p2']);
    expect(updated.id, user.id);
    expect(db.users[user.id]!.favList, ['p1', 'p2']);
  });

  test('updateFavList emits an error when saving fails', () async {
    await cubit.signUp('Sara', 'sara@example.com', 'secret-1');
    final user = (cubit.state as UserSuccess).user;
    db.error = StateError('permission-denied');

    final states = await record(cubit, () => cubit.updateFavList(user, ['p1']));

    expect(states.last, isA<UserError>());
  });

  test('restoreSession emits the saved user', () async {
    await db.signUp(name: 'Sara', email: 's@example.com', password: 'secret-1');

    expect(await cubit.restoreSession(), isTrue);
    expect((cubit.state as UserSuccess).user.name, 'Sara');
  });

  test('restoreSession is false when signed out or offline', () async {
    expect(await cubit.restoreSession(), isFalse);

    db.error = StateError('offline');
    expect(await cubit.restoreSession(), isFalse);
    expect(cubit.state, isA<UserInitial>());
  });

  test('sendPasswordReset returns null or a message', () async {
    expect(await cubit.sendPasswordReset('sara@example.com'), isNull);
    expect(db.calls, contains('sendPasswordReset:sara@example.com'));

    db.error = FirebaseException(plugin: 'auth', code: 'too-many-requests');
    expect(
      await cubit.sendPasswordReset('sara@example.com'),
      contains('Too many attempts'),
    );
  });

  test('signOut emits logged out', () async {
    final states = await record(cubit, cubit.signOut);

    expect(states, [isA<UserLoading>(), isA<UserLoggedOut>()]);
    expect(db.calls, contains('signOut'));
  });
}
