import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/firebase/firebase_db.dart';
import '../models/user_model.dart';
import 'states.dart';

/// Follows the signed-in account and what it keeps.
///
/// The actions return null when they worked, or a message to show.
class UserCubit extends Cubit<UserState> {
  UserCubit(this._db) : super(UserState(user: _db.currentUser)) {
    if (state.user case final user?) _follow(user);
    _accounts = _db.accountChanges().listen(_onAccount, onError: (_) {});
  }

  final FirebaseDataBase _db;
  late final StreamSubscription<UserModel?> _accounts;
  StreamSubscription<UserModel>? _document;
  Timer? _retry;

  void _onAccount(UserModel? account) {
    if (account?.id == state.user?.id) return;
    _retry?.cancel();
    unawaited(_document?.cancel());
    _document = null;
    emit(UserState(user: account, busy: state.busy));
    if (account != null) _follow(account);
  }

  void _follow(UserModel account) {
    _document = _db
        .watchUser(account)
        .listen(
          (user) => emit(UserState(user: user, busy: state.busy)),
          // The account itself is known without its document.
          onError: (_) => _retry = Timer(retryAfter, () => _follow(account)),
        );
  }

  Future<String?> _run(Future<void> Function() action) async {
    // Never null: that would mean that this action worked.
    if (state.busy) return 'Please wait a moment.';
    emit(state.withBusy(true));
    try {
      await action();
      return null;
    } catch (error) {
      return friendlyErrorMessage(error);
    } finally {
      if (!isClosed) emit(state.withBusy(false));
    }
  }

  Future<String?> signUp(String name, String email, String password) =>
      _run(() => _db.signUp(name: name, email: email, password: password));

  Future<String?> signIn(String email, String password) =>
      _run(() => _db.signIn(email, password));

  Future<String?> sendPasswordReset(String email) =>
      _run(() => _db.sendPasswordReset(email));

  Future<String?> signOut() => _run(_db.signOut);

  Future<String?> deleteAccount(String password) =>
      _run(() => _db.deleteAccount(password));

  /// Not a reason to wait: the new name shows at once and is sent when there
  /// is a connection.
  Future<String?> changeName(String name) async {
    final user = state.user;
    if (user == null) return null;
    if (!user.isLoaded) return friendlyErrorMessage(noConnection);
    try {
      await _db.changeName(user.id, name);
      return null;
    } catch (error) {
      return friendlyErrorMessage(error);
    }
  }

  @override
  Future<void> close() {
    _retry?.cancel();
    unawaited(_accounts.cancel());
    unawaited(_document?.cancel());
    return super.close();
  }
}
