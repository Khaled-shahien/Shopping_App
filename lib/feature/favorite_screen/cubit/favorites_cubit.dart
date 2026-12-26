import 'dart:async';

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
  FavoritesCubit(this._db, this._store, UserCubit users)
    : _onPhone = _store.readList<String>(storageKey).toSet(),
      super(const {}) {
    _onUser(users.state.user);
    _users = users.stream.map((state) => state.user).listen(_onUser);
  }

  static const storageKey = 'guest.favorites';

  final FirebaseDataBase _db;
  final JsonStore _store;
  late final StreamSubscription<UserModel?> _users;

  UserModel? _user;

  /// Favorites from before the sign-in, until the account has them.
  Set<String> _onPhone;

  void _onUser(UserModel? user) {
    final isNew = user != null && user.id != _user?.id;
    _user = user;
    _show();
    if (isNew) unawaited(_moveToAccount(user.id));
  }

  void _show() => emit(Set.unmodifiable({...?_user?.favorites, ..._onPhone}));

  Future<void> _moveToAccount(String userId) async {
    final moving = _onPhone;
    if (moving.isEmpty) return;
    try {
      await _db.addFavorites(userId, moving);
    } catch (_) {
      return; // They stay on the phone until the next start.
    }
    _keepOnPhone(_onPhone.difference(moving));
  }

  void _keepOnPhone(Set<String> ids) {
    _onPhone = ids;
    unawaited(_store.write(storageKey, ids.toList()));
  }

  bool isFavorite(ProductModel product) =>
      state.contains(product.id) || state.contains(product.name);

  /// Changes the heart at once. Returns false, after changing it back, when
  /// the account refuses the change.
  Future<bool> toggle(ProductModel product) async {
    final both = {product.id, product.name};
    final adding = !isFavorite(product);
    final user = _user;

    if (user == null) {
      _keepOnPhone(
        adding ? {..._onPhone, product.id} : _onPhone.difference(both),
      );
      _show();
      return true;
    }

    if (!adding && _onPhone.intersection(both).isNotEmpty) {
      _keepOnPhone(_onPhone.difference(both));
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
