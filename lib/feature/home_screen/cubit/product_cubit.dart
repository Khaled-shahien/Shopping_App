import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:shopping_app/core/errors/error_messages.dart';
import 'package:shopping_app/feature/home_screen/model/product_model.dart';

import '../../../core/firebase/firebase_db.dart';

part 'product_state.dart';

/// Loads the catalog and applies search, category and price together, so
/// changing one filter keeps the others.
class ProductCubit extends Cubit<ProductState> {
  ProductCubit({required this.firebaseDataBase}) : super(ProductInitial());

  static const allCategories = 'All';

  FirebaseDataBase firebaseDataBase;
  List<ProductModel> products = [];
  List<ProductModel> filteredProducts = [];

  String _query = '';
  String _category = allCategories;
  double? _maxPrice;

  String get query => _query;
  String get category => _category;
  double? get maxPrice => _maxPrice;
  bool get hasFilters =>
      _query.isNotEmpty || _category != allCategories || _maxPrice != null;

  /// Highest price in the catalog, used as the end of the price slider.
  double get highestPrice =>
      products.fold(0, (max, p) => p.price > max ? p.price : max);

  Future<void> getProducts() async {
    emit(ProductLoading());
    try {
      products = await firebaseDataBase.getProducts();
      _apply();
    } catch (e) {
      emit(ProductError(friendlyErrorMessage(e)));
    }
  }

  void filterProductsByType(String productType) {
    _category = productType;
    _apply();
  }

  void searchProducts(String query) {
    _query = query.trim();
    _apply();
  }

  void filterProducts({String? category, double? maxPrice}) {
    _category = category ?? allCategories;
    _maxPrice = maxPrice;
    _apply();
  }

  void clearFilters() {
    _query = '';
    _category = allCategories;
    _maxPrice = null;
    _apply();
  }

  void _apply() {
    final needle = _query.toLowerCase();
    final maxPrice = _maxPrice;
    filteredProducts = products
        .where(
          (p) =>
              (_category == allCategories || p.category == _category) &&
              (maxPrice == null || p.price <= maxPrice) &&
              p.name.toLowerCase().contains(needle),
        )
        .toList();
    emit(ProductSuccess(filteredProducts));
  }
}
