import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/firebase/firebase_db.dart';
import '../../authentication/models/user_model.dart';
import '../../home_screen/model/product_model.dart';

/// The signed-in user's favorites, shared by the grid, the details screen and
/// the favorites tab so that they always agree.
///
/// Entries are product ids. Earlier versions of the app stored product names,
/// so a name still counts as a favorite and is replaced on the next toggle.
class FavoritesCubit extends Cubit<Set<String>> {
  FavoritesCubit(this._db) : super(const {});

  final FirebaseDataBase _db;
  String? _userId;
  Future<void> _pendingWrite = Future.value();

  void load(UserModel user) {
    _userId = user.id;
    emit(Set.unmodifiable(user.favList));
  }

  void clear() {
    _userId = null;
    emit(const {});
  }

  bool isFavorite(ProductModel product) =>
      state.contains(product.key) || state.contains(product.name);

  /// Updates the UI at once and saves in the background. Returns false, after
  /// undoing this product's change, when saving fails.
  Future<bool> toggle(ProductModel product) async {
    final userId = _userId;
    if (userId == null) return false;

    final wasFavorite = isFavorite(product);
    _set(product, favorite: !wasFavorite);

    // Writes run one after another so that quick taps cannot arrive out of
    // order and leave an older list on the server.
    final write = _pendingWrite.then(
      (_) => _userId == userId
          ? _db.updateFavList(userId, state.toList())
          : Future<void>.value(),
    );
    _pendingWrite = write.catchError((_) {});

    try {
      await write;
      return true;
    } catch (_) {
      if (!isClosed && _userId == userId) {
        _set(product, favorite: wasFavorite);
      }
      return false;
    }
  }

  void _set(ProductModel product, {required bool favorite}) {
    final next = {...state}
      ..remove(product.name)
      ..remove(product.key);
    if (favorite) next.add(product.key);
    emit(Set.unmodifiable(next));
  }
}
