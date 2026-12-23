import 'package:flutter/material.dart';
import 'package:shopping_app/core/firebase/demo_catalog.dart';
import 'package:shopping_app/core/firebase/firebase_db.dart';
import 'package:shopping_app/feature/authentication/models/user_model.dart';
import 'package:shopping_app/feature/home_screen/model/product_model.dart';
import 'package:shopping_app/main.dart';

/// Runs the full app with in-memory data and no Firebase project:
///
///     flutter run -t tool/demo_main.dart
///
/// Any email and any password of six or more characters can sign in. Data is
/// lost when the app closes.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp(database: DemoDatabase()));
}

class DemoDatabase implements FirebaseDataBase {
  UserModel? _user;

  final List<ProductModel> _products = [
    for (final (index, product) in buildDemoCatalog().indexed)
      product..id = 'demo-$index',
  ];

  Future<T> _reply<T>(T value) =>
      Future.delayed(const Duration(milliseconds: 400), () => value);

  @override
  Future<UserModel> signUp({
    required String name,
    required String email,
    required String password,
  }) => _reply(
    _user = UserModel(id: 'demo', name: name, email: email, favList: []),
  );

  @override
  Future<UserModel> signIn(String email, String password) => _reply(
    _user ??= UserModel(
      id: 'demo',
      name: 'Demo Shopper',
      email: email,
      favList: [],
    ),
  );

  @override
  Future<UserModel?> getCurrentUser() => _reply(null);

  @override
  Future<void> sendPasswordReset(String email) => _reply(null);

  @override
  Future<void> updateFavList(String userId, List<String> favList) async {
    _user = _user?.copyWith(favList: favList);
  }

  @override
  Future<void> signOut() async => _user = null;

  @override
  Future<void> productToFirebase() async {}

  @override
  Future<List<ProductModel>> getProducts() => _reply(_products);
}
