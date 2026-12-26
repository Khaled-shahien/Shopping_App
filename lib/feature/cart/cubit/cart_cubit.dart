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
  CartCubit(this._db, this._store, UserCubit users) : super(const []) {
    _onUser(users.state.user);
    _users = users.stream.map((state) => state.user).listen(_onUser);
  }

  static const _sizesKey = 'usualSizes';

  /// The most lines that an account can hold (see `firestore.rules`).
  static const maxLines = 100;

  final FirebaseDataBase _db;
  final JsonStore _store;
  late final StreamSubscription<UserModel?> _users;

  UserModel? _user;

  /// What is only on this phone: the bag of a guest, or lines that the account
  /// of [userId] does not have yet.
  static String keyFor(String? userId) =>
      userId == null ? 'guest.bag' : 'waiting.bag.$userId';

  List<BagLine> _onPhone(String? userId) => _store
      .readList<Map<String, dynamic>>(keyFor(userId))
      .map(BagLine.tryParse)
      .nonNulls
      .toList();

  void _keepOnPhone(String? userId, Iterable<BagLine> lines) => unawaited(
    _store.write(keyFor(userId), [for (final line in lines) line.toMap()]),
  );

  int get count => state.fold(0, (sum, line) => sum + line.quantity);

  void _onUser(UserModel? user) {
    final previous = _user;
    _user = user;
    if (user == null) {
      if (previous != null) unawaited(_store.remove(_sizesKey));
      return _show();
    }

    // From here on it belongs to this person and to nobody who signs in later.
    final guest = _onPhone(null);
    if (guest.isNotEmpty) {
      _keepOnPhone(user.id, _merge(_onPhone(user.id), guest));
      _keepOnPhone(null, const []);
    }
    _show();
    final wasLoaded = previous?.id == user.id && previous!.isLoaded;
    if (user.isLoaded && !wasLoaded) unawaited(_moveToAccount(user));
  }

  /// Both lists; the larger quantity counts for a line that is in both.
  static Iterable<BagLine> _merge(List<BagLine> first, List<BagLine> second) {
    final lines = {for (final line in first) line.key: line};
    for (final line in second) {
      final other = lines[line.key];
      if (other == null || other.quantity < line.quantity) {
        lines[line.key] = line;
      }
    }
    return lines.values;
  }

  /// The bag of the account together with what is still only on this phone.
  void _show() {
    final lines = {
      for (final line in _merge([...?_user?.bag], _onPhone(_user?.id)))
        line.key: line,
    };
    // Keeps the lines where they were, so that nothing jumps under a finger.
    emit(
      List.unmodifiable([
        for (final shown in state) ?lines.remove(shown.key),
        ...lines.values,
      ]),
    );
  }

  /// Gives the account as many lines as it can hold. The others, and all of
  /// them when it refuses, stay on this phone until the next start.
  Future<void> _moveToAccount(UserModel user) async {
    final saved = {for (final line in user.bag) line.key: line};
    var room = maxLines - saved.length;
    final moving = [
      for (final line in _onPhone(user.id))
        if (saved.containsKey(line.key) || room-- > 0) line,
    ];
    final larger = {
      for (final line in moving)
        if (line.quantity > (saved[line.key]?.quantity ?? 0)) line.key: line,
    };
    if (larger.isNotEmpty) {
      try {
        await _db.changeBag(user.id, larger);
      } catch (_) {
        return;
      }
    }
    _keepOnPhone(
      user.id,
      _onPhone(user.id).where((line) => !moving.contains(line)),
    );
    if (!isClosed) _show();
  }

  /// Removes what this phone keeps for a deleted account.
  Future<void> forget(String userId) => _store.remove(keyFor(userId));

  /// Applies [changes] by key; null removes a line.
  Future<bool> _change(Map<String, BagLine?> changes) async {
    if (changes.isEmpty) return true;
    List<BagLine> apply(List<BagLine> lines) => [
      for (final line in lines)
        if (changes.containsKey(line.key)) ?changes[line.key] else line,
      for (final MapEntry(:key, :value) in changes.entries)
        if (value != null && !lines.any((line) => line.key == key)) value,
    ];

    final user = _user;
    if (user == null || !user.isLoaded) {
      _keepOnPhone(user?.id, apply(_onPhone(user?.id)));
      _show();
      return true;
    }

    final (waiting, others) = _split(_onPhone(user.id), changes);
    if (waiting.isNotEmpty) _keepOnPhone(user.id, others);
    emit(List.unmodifiable(apply(state)));
    try {
      await _db.changeBag(user.id, changes);
      return true;
    } catch (_) {
      if (waiting.isNotEmpty) {
        final (_, others) = _split(_onPhone(user.id), changes);
        _keepOnPhone(user.id, [...waiting, ...others]);
      }
      if (!isClosed) _show();
      return false;
    }
  }

  /// The [lines] that [changes] is about, and the others.
  static (List<BagLine>, List<BagLine>) _split(
    List<BagLine> lines,
    Map<String, BagLine?> changes,
  ) => (
    [...lines.where((line) => changes.containsKey(line.key))],
    [...lines.where((line) => !changes.containsKey(line.key))],
  );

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
