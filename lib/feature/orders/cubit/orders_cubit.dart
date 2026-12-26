import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/storage/json_store.dart';
import '../../authentication/cubit/logic.dart';
import '../model/order_model.dart';

/// Demo orders, newest first. They are kept on this phone, separately for
/// every account. Orders from before a sign-in go with it.
class OrdersCubit extends Cubit<List<OrderModel>> {
  OrdersCubit(this._store, UserCubit users, {DateTime Function()? now})
    : _now = now ?? DateTime.now,
      super(const []) {
    _onUser(users.state.user?.id);
    _users = users.stream.map((state) => state.user?.id).listen(_onUser);
  }

  static const _numberKey = 'orders.lastNumber';

  final JsonStore _store;
  final DateTime Function() _now;
  late final StreamSubscription<String?> _users;

  String? _userId;
  bool _loaded = false;

  static String keyFor(String? userId) => 'orders.${userId ?? 'guest'}';

  List<OrderModel> _read(String? userId) => _store
      .readList<Map<String, dynamic>>(keyFor(userId))
      .map(OrderModel.tryParse)
      .nonNulls
      .toList();

  void _onUser(String? userId) {
    if (_loaded && userId == _userId) return;
    _loaded = true;
    _userId = userId;
    final mine = _read(userId);
    if (userId == null) return emit(mine);

    final guest = _read(null);
    if (guest.isEmpty) return emit(mine);
    _save(
      [...guest, ...mine]..sort((a, b) => b.placedAt.compareTo(a.placedAt)),
    );
    unawaited(_store.remove(keyFor(null)));
  }

  void _save(List<OrderModel> orders) {
    unawaited(
      _store.write(keyFor(_userId), [
        for (final order in orders) order.toJson(),
      ]),
    );
    emit(orders);
  }

  OrderModel place(List<OrderLine> lines) {
    if (lines.isEmpty) throw ArgumentError('An order needs at least one item');
    // Counted for the whole phone, so that no two orders share a number.
    final number = switch (_store.read(_numberKey)) {
      final int last => last + 1,
      _ => 1,
    };
    unawaited(_store.write(_numberKey, number));
    final order = OrderModel(
      number: number,
      lines: List.unmodifiable(lines),
      placedAt: _now(),
    );
    _save([order, ...state]);
    return order;
  }

  /// Removes the orders of a deleted account from this phone.
  Future<void> forget(String userId) => _store.remove(keyFor(userId));

  @override
  Future<void> close() {
    unawaited(_users.cancel());
    return super.close();
  }
}
