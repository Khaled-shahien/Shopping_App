import 'dart:async';
import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/firebase/firebase_db.dart';
import '../../../core/storage/json_store.dart';
import '../../authentication/cubit/logic.dart';
import '../../authentication/models/user_model.dart';
import '../../home_screen/model/product_model.dart';

/// The favorites, shared by the grid, the details screen and the favorites
/// tab so that they always agree. Without an account they stay on this phone;
/// signing in adds them to the account.
///
/// Entries are product ids. The first versions of the app stored product
/// names, so a name still counts and is removed with the id.
class FavoritesCubit extends Cubit<Set<String>> {
  FavoritesCubit(this._db, this._store, UserCubit users) : super(const {}) {
    _onUser(users.state.user);
    _users = users.stream.map((state) => state.user).listen(_onUser);
  }

  /// The most favorites that an account can hold (see `firestore.rules`).
  static const maxFavorites = 500;

  final FirebaseDataBase _db;
  final JsonStore _store;
  late final StreamSubscription<UserModel?> _users;

  UserModel? _user;

  /// What is only on this phone: the favorites of a guest, or those that the
  /// account of [userId] does not have yet.
  static String keyFor(String? userId) =>
      userId == null ? 'guest.favorites' : 'waiting.favorites.$userId';

  Set<String> _onPhone(String? userId) =>
      _store.readList<String>(keyFor(userId)).toSet();

  void _keepOnPhone(String? userId, Set<String> ids) =>
      unawaited(_store.write(keyFor(userId), ids.toList()));

  void _onUser(UserModel? user) {
    final previous = _user;
    _user = user;
    if (user == null) return _show();

    // From here on they belong to this person and to nobody who signs in later.
    final guest = _onPhone(null);
    if (guest.isNotEmpty) {
      _keepOnPhone(user.id, {..._onPhone(user.id), ...guest});
      _keepOnPhone(null, const {});
    }
    _show();
    final wasLoaded = previous?.id == user.id && previous!.isLoaded;
    if (user.isLoaded && !wasLoaded) unawaited(_moveToAccount(user));
  }

  void _show() =>
      emit(Set.unmodifiable({...?_user?.favorites, ..._onPhone(_user?.id)}));

  /// Gives the account as many as it can hold. The others, and all of them
  /// when it refuses, stay on this phone until the next start.
  Future<void> _moveToAccount(UserModel user) async {
    final waiting = _onPhone(user.id);
    final missing = waiting
        .difference(user.favorites)
        .take(max(0, maxFavorites - user.favorites.length))
        .toSet();
    if (missing.isNotEmpty) {
      try {
        await _db.addFavorites(user.id, missing);
      } catch (_) {
        return;
      }
    }
    final left = _onPhone(user.id)
        .difference(missing)
        .difference(user.favorites);
    if (waiting.isNotEmpty) _keepOnPhone(user.id, left);
  }

  /// Removes what this phone keeps for a deleted account.
  Future<void> forget(String userId) => _store.remove(keyFor(userId));

  bool isFavorite(ProductModel product) =>
      state.contains(product.id) || state.contains(product.name);

  /// Changes the heart at once. Returns false, after changing it back, when
  /// the account refuses the change.
  Future<bool> toggle(ProductModel product) async {
    final both = {product.id, product.name};
    final adding = !isFavorite(product);
    final user = _user;
    final onPhone = _onPhone(user?.id);

    if (user == null || !user.isLoaded) {
      _keepOnPhone(
        user?.id,
        adding ? {...onPhone, product.id} : onPhone.difference(both),
      );
      _show();
      return true;
    }

    final waiting = adding ? const <String>{} : onPhone.intersection(both);
    if (waiting.isNotEmpty) {
      _keepOnPhone(user.id, onPhone.difference(both));
    }
    emit(
      Set.unmodifiable(
        adding ? {...state, product.id} : state.difference(both),
      ),
    );
    try {
      adding
          ? await _db.addFavorites(user.id, [product.id])
          : await _db.removeFavorites(user.id, both);
      return true;
    } catch (_) {
      if (waiting.isNotEmpty) {
        _keepOnPhone(user.id, {..._onPhone(user.id), ...waiting});
      }
      if (!isClosed) _show();
      return false;
    }
  }

  @override
  Future<void> close() {
    unawaited(_users.cancel());
    return super.close();
  }
}
