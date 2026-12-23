import 'package:firebase_core/firebase_core.dart';
import 'package:shopping_app/core/firebase/firebase_db.dart';
import 'package:shopping_app/feature/authentication/models/user_model.dart';
import 'package:shopping_app/feature/home_screen/model/product_model.dart';

/// In-memory stand-in for [FirebaseDataBase] so cubits can be tested
/// without Firebase. Set [error] to make every call throw it.
class FakeFirebaseDataBase implements FirebaseDataBase {
  FakeFirebaseDataBase({this.products = const [], this.error});

  List<ProductModel> products;
  Object? error;

  final Map<String, UserModel> users = {};
  final Map<String, String> passwords = {};
  final List<String> calls = [];

  void _maybeThrow() {
    if (error != null) throw error!;
  }

  @override
  Future<List<ProductModel>> getProducts() async {
    calls.add('getProducts');
    _maybeThrow();
    return products;
  }

  @override
  Future<UserModel> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    calls.add('signUp');
    _maybeThrow();
    final user = UserModel(
      id: 'uid-${users.length + 1}',
      name: name,
      email: email,
      favList: [],
    );
    users[user.id] = user;
    passwords[email] = password;
    return user;
  }

  @override
  Future<UserModel> signIn(String email, String password) async {
    calls.add('signIn');
    _maybeThrow();
    if (passwords[email] != password) {
      throw FirebaseException(plugin: 'auth', code: 'wrong-password');
    }
    return users.values.firstWhere((u) => u.email == email);
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    calls.add('getCurrentUser');
    _maybeThrow();
    return users.values.isEmpty ? null : users.values.first;
  }

  @override
  Future<void> updateFavList(String userId, List<String> favList) async {
    calls.add('updateFavList');
    _maybeThrow();
    users[userId] = users[userId]!.copyWith(favList: favList);
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    calls.add('sendPasswordReset:$email');
    _maybeThrow();
  }

  @override
  Future<void> signOut() async {
    calls.add('signOut');
    _maybeThrow();
  }

  @override
  Future<void> productToFirebase() async {
    calls.add('productToFirebase');
    _maybeThrow();
  }
}

ProductModel product(
  String name, {
  double price = 10,
  String category = 'Clothes',
}) {
  return ProductModel(
    id: name.toLowerCase().replaceAll(' ', '-'),
    name: name,
    price: price,
    image: 'https://example.com/$name.png',
    description: '$name description',
    category: category,
  );
}
