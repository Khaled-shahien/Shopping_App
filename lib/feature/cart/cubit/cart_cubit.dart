import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/firebase/firebase_db.dart';
import '../../../core/storage/json_store.dart';
import '../../authentication/cubit/logic.dart';
import '../../authentication/models/user_model.dart';
import '../../home_screen/model/product_model.dart';
import '../model/bag_line.dart';

/// The shopping bag. Without an account it stays on this phone; signing in
/// adds it to the bag of the account, which every phone of that person shows.
///
/// Changes show at once. The returned futures answer false, after the bag
/// went back, when the account refuses the change.
class CartCubit extends Cubit<List<BagLine>> {
  CartCubit(this._db, this._store, UserCubit users)
    : _onPhone = _store
          .readList<Map<String, dynamic>>(storageKey)
          .map(BagLine.tryParse)
          .nonNulls
          .toList(),
      super(const []) {
    _onUser(users.state.user);
    _users = users.stream.map((state) => state.user).listen(_onUser);
  }

  static const storageKey = 'guest.bag';
  static const _sizesKey = 'usualSizes';

  /// The most lines that an account can hold (see `firestore.rules`).
  static const maxLines = 100;

  final FirebaseDataBase _db;
  final JsonStore _store;
  late final StreamSubscription<UserModel?> _users;

  UserModel? _user;

  /// The bag from before the sign-in, until the account has it.
  List<BagLine> _onPhone;

  int get count => state.fold(0, (sum, line) => sum + line.quantity);

  void _onUser(UserModel? user) {
    final previous = _user;
    _user = user;
    _show();
    if (user == null && previous != null) {
      unawaited(_store.remove(_sizesKey));
    } else if (user != null && user.id != previous?.id) {
      unawaited(_moveToAccount(user.id));
    }
  }

  /// The bag of the account and, on top, what is still only on this phone.
  void _show() {
    final lines = {
      for (final line in [...?_user?.bag, ..._onPhone]) line.key: line,
    };
    // Keeps the lines where they were, so that nothing jumps under a finger.
    emit(
      List.unmodifiable([
        for (final shown in state) ?lines.remove(shown.key),
        ...lines.values,
      ]),
    );
  }

  /// The quantity chosen on this phone wins over the one in the account.
  Future<void> _moveToAccount(String userId) async {
    final moving = _onPhone;
    if (moving.isEmpty) return;
    try {
      await _db.changeBag(userId, {for (final line in moving) line.key: line});
    } catch (_) {
      return; // It stays on the phone until the next start.
    }
    _keepOnPhone([
      for (final line in _onPhone)
        if (!moving.contains(line)) line,
    ]);
    if (!isClosed) _show();
  }

  void _keepOnPhone(List<BagLine> lines) {
    _onPhone = lines;
    unawaited(
      _store.write(storageKey, [for (final line in lines) line.toMap()]),
    );
  }

  /// Applies [changes] by key; null removes a line.
  Future<bool> _change(Map<String, BagLine?> changes) async {
    List<BagLine> apply(List<BagLine> lines) => [
      for (final line in lines)
        if (changes.containsKey(line.key)) ?changes[line.key] else line,
      for (final MapEntry(:key, :value) in changes.entries)
        if (value != null && !lines.any((line) => line.key == key)) value,
    ];

    final user = _user;
    if (user == null) {
      _keepOnPhone(apply(_onPhone));
      emit(List.unmodifiable(_onPhone));
      return true;
    }

    if (_onPhone.any((line) => changes.containsKey(line.key))) {
      _keepOnPhone([
        for (final line in _onPhone)
          if (!changes.containsKey(line.key)) line,
      ]);
    }
    emit(List.unmodifiable(apply(state)));
    try {
      await _db.changeBag(user.id, changes);
      return true;
    } catch (_) {
      if (!isClosed) _show();
      return false;
    }
  }

  /// Adds one [product]. Does nothing when the bag cannot take more.
  Future<bool> add(ProductModel product, {String? size}) async {
    final key = BagLine.keyOf(product.id, size);
    final line = state.where((line) => line.key == key).firstOrNull;
    if (line == null && state.length >= maxLines) return false;
    if (size != null) {
      unawaited(
        _store.write(_sizesKey, {..._usualSizes, product.category: size}),
      );
    }
    return _change({
      key:
          line?.withQuantity(line.quantity + 1) ??
          BagLine(productId: product.id, size: size),
    });
  }

  /// Adds [lines] to what is in the bag already, as far as it can take them.
  Future<bool> addAll(Iterable<BagLine> lines) {
    final changes = <String, BagLine>{};
    var room = maxLines - state.length;
    for (final line in lines) {
      final inBag = state.where((other) => other.key == line.key).firstOrNull;
      if (inBag == null && room-- <= 0) continue;
      changes[line.key] = line.withQuantity(
        line.quantity + (inBag?.quantity ?? 0),
      );
    }
    return _change(changes);
  }

  /// Zero or less removes the line; larger values stop at the maximum.
  Future<bool> setQuantity(BagLine line, int quantity) =>
      _change({line.key: quantity <= 0 ? null : line.withQuantity(quantity)});

  /// Puts [lines] back, after an undo.
  Future<bool> restore(Iterable<BagLine> lines) =>
      _change({for (final line in lines) line.key: line});

  Future<bool> removeAll(Iterable<BagLine> lines) =>
      _change({for (final line in lines) line.key: null});

  Map<String, dynamic> get _usualSizes => switch (_store.read(_sizesKey)) {
    final Map<String, dynamic> sizes => sizes,
    _ => const {},
  };

  /// The size this person took last in the same category, if [product] has it.
  String? usualSize(ProductModel product) {
    final size = _usualSizes[product.category];
    return product.sizes.contains(size) ? size as String : null;
  }

  @override
  Future<void> close() {
    unawaited(_users.cancel());
    return super.close();
  }
}
