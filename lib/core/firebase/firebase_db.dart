import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:shopping_app/feature/home_screen/model/product_model.dart';

import '../../feature/authentication/models/user_model.dart';
import 'demo_catalog.dart';

class FirebaseDataBase {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<UserModel> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    UserCredential credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    UserModel user = UserModel(
      id: credential.user!.uid,
      name: name,
      email: email,
      favList: [],
    );

    await _firestore.collection('users').doc(user.id).set(user.toMap());
    return user;
  }

  Future<UserModel> signIn(String email, String password) async {
    UserCredential credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    DocumentSnapshot doc = await _firestore
        .collection('users')
        .doc(credential.user!.uid)
        .get();

    return _userFrom(credential.user!, doc);
  }

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  /// Reads the profile document, falling back to the account itself when the
  /// document is missing (for example when sign-up was interrupted).
  UserModel _userFrom(User account, DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    if (data != null) return UserModel.fromMap({...data, 'id': account.uid});
    return UserModel(
      id: account.uid,
      name: account.displayName ?? '',
      email: account.email ?? '',
      favList: [],
    );
  }

  Future<UserModel?> getCurrentUser() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return null;

    DocumentSnapshot doc = await _firestore
        .collection('users')
        .doc(currentUser.uid)
        .get();

    return _userFrom(currentUser, doc);
  }

  Future<void> updateFavList(String userId, List<String> favList) async {
    await _firestore.collection('users').doc(userId).set({
      'favList': favList,
    }, SetOptions(merge: true));
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Seeds the demo catalog. Run once against a new Firebase project; calling
  /// it again adds the products a second time.
  Future<void> productToFirebase() async {
    for (final product in buildDemoCatalog()) {
      final docRef = _firestore.collection('products').doc();
      product.id = docRef.id;
      await docRef.set(product.toJson());
    }
  }

  Future<List<ProductModel>> getProducts() async {
    QuerySnapshot querySnapshot = await _firestore.collection('products').get();

    List<ProductModel> products = querySnapshot.docs
        .map(
          (doc) => ProductModel.fromJson({
            ...doc.data() as Map<String, dynamic>,
            'id': doc.id,
          }),
        )
        .toList();

    return products;
  }
}
