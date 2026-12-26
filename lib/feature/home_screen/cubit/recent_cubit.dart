import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/storage/json_store.dart';
import '../../authentication/cubit/logic.dart';

/// Ids of the products looked at last, newest first. Kept on this phone and
/// forgotten when somebody signs out.
class RecentCubit extends Cubit<List<String>> {
  RecentCubit(this._store, UserCubit users)
    : super(_store.readList<String>(storageKey)) {
    var signedIn = users.state.user != null;
    _users = users.stream.listen((state) {
      if (signedIn && state.user == null) _save(const []);
      signedIn = state.user != null;
    });
  }

  static const storageKey = 'recentlySeen';
  static const _limit = 12;

  final JsonStore _store;
  late final StreamSubscription<Object?> _users;

  void see(String productId) => _save(
    [productId, ...state.where((id) => id != productId)].take(_limit).toList(),
  );

  void _save(List<String> ids) {
    unawaited(_store.write(storageKey, ids));
    emit(ids);
  }

  @override
  Future<void> close() {
    unawaited(_users.cancel());
    return super.close();
  }
}
