import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/firebase/firebase_db.dart';
import '../model/product_filter.dart';
import '../model/product_model.dart';

part 'product_state.dart';

/// Follows the catalog and holds what the shopper is looking for in it.
class ProductCubit extends Cubit<ProductState> {
  ProductCubit(this._db) : super(ProductState()) {
    _listen();
  }

  /// How long the phone's copy may be shown before the shopper is told that
  /// there is no connection. A normal start takes less.
  static const offlineAfter = Duration(seconds: 4);

  final FirebaseDataBase _db;
  StreamSubscription<Catalog>? _catalog;
  Timer? _offline;

  void _listen() {
    unawaited(_catalog?.cancel());
    _catalog = _db.watchProducts().listen(_onCatalog, onError: _onError);
  }

  void _onCatalog(Catalog catalog) {
    _offline?.cancel();
    if (catalog.fromCache) {
      if (catalog.products.isEmpty) return _onError(noConnection);
      _offline = Timer(offlineAfter, () => emit(state.copyWith(offline: true)));
    }
    emit(
      state.copyWith(
        status: CatalogStatus.ready,
        products: catalog.products,
        offline: catalog.fromCache && state.offline,
      ),
    );
  }

  void _onError(Object error) {
    // Products that are already on the screen are better than a message.
    if (state.products.isNotEmpty) return;
    emit(
      state.copyWith(
        status: CatalogStatus.failure,
        error: friendlyErrorMessage(error),
      ),
    );
  }

  /// Asks again. Completes with the first answer.
  Future<void> refresh() async {
    if (state.products.isEmpty) {
      emit(state.copyWith(status: CatalogStatus.loading));
    }
    final answer = stream.first.then<void>((_) {}, onError: (_) {});
    _listen();
    await answer.timeout(const Duration(seconds: 8), onTimeout: () {});
  }

  void show(ProductFilter filter) => emit(state.copyWith(filter: filter));

  void search(String query) => show(state.filter.withQuery(query));

  void showCategory(String? category) =>
      show(state.filter.withCategory(category));

  void clearFilters() => show(const ProductFilter());

  @override
  Future<void> close() {
    _offline?.cancel();
    unawaited(_catalog?.cancel());
    return super.close();
  }
}
