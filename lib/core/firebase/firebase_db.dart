import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../feature/authentication/models/user_model.dart';
import '../../feature/cart/model/bag_line.dart';
import '../../feature/home_screen/model/product_model.dart';

/// Products as Firestore has them right now. [fromCache] is true while the
/// phone shows its own copy because the server has not answered.
typedef Catalog = ({List<ProductModel> products, bool fromCache});

/// An error ends a Firestore stream. The cubits listen again after this time.
const retryAfter = Duration(seconds: 30);

/// The only class that talks to Firebase.
///
/// Firestore keeps a copy on the phone: reads and writes work without a
/// connection and are sent later. The future of a write therefore completes
/// only once the server has it, so nothing in the app waits for one.
class FirebaseDataBase {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _triedToRemovePassword = false;

  DocumentReference<Map<String, dynamic>> _userDocument(String userId) =>
      _firestore.collection('users').doc(userId);

  UserModel? _account(User? user) => user == null
      ? null
      : UserModel(
          id: user.uid,
          name: user.displayName ?? '',
          email: user.email ?? '',
        );

  /// The signed-in account, known without a connection.
  UserModel? get currentUser => _account(_auth.currentUser);

  /// The account whenever somebody signs in or out.
  Stream<UserModel?> accountChanges() => _auth.authStateChanges().map(_account);

  /// [account] together with its document, now and after every change.
  Stream<UserModel> watchUser(UserModel account) {
    _triedToRemovePassword = false;
    return _userDocument(account.id)
        .snapshots()
        // "Not in the copy on this phone" does not mean that there is none.
        .where((document) => document.exists || !document.metadata.isFromCache)
        .map((document) {
          final data = document.data() ?? const {};
          if (data.containsKey('password')) _removePassword(account.id);
          return UserModel.fromMap(account, data);
        });
  }

  /// The first versions of the app stored the password in the document.
  void _removePassword(String userId) {
    if (_triedToRemovePassword) return;
    _triedToRemovePassword = true;
    _userDocument(userId)
        .set({'password': FieldValue.delete()}, SetOptions(merge: true))
        .ignore();
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    // The account exists from here on. The name is saved in both places, and
    // a problem with either must not look like a failed sign-up.
    final user = credential.user!;
    user.updateDisplayName(name).ignore();
    _userDocument(user.uid).set({
      'id': user.uid,
      'name': name,
      'email': email,
    }, SetOptions(merge: true)).ignore();
  }

  Future<void> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  Future<void> signOut() => _auth.signOut();

  Future<void> changeName(String userId, String name) {
    _auth.currentUser?.updateDisplayName(name).ignore();
    return _userDocument(userId).set({'name': name}, SetOptions(merge: true));
  }

  /// Deletes the account and everything stored with it. Firebase asks for a
  /// recent sign-in, so the password is needed once more.
  Future<void> deleteAccount(String password) async {
    final user = _auth.currentUser!;
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: user.email!, password: password),
    );
    // A transaction fails without a connection. A plain delete would wait for
    // one, and erase the data of an account that was not deleted.
    await _firestore.runTransaction(
      (transaction) async => transaction.delete(_userDocument(user.uid)),
      timeout: const Duration(seconds: 15),
    );
    await user.delete();
  }

  Future<void> addFavorites(String userId, Iterable<String> ids) =>
      _userDocument(userId).set({
        'favList': FieldValue.arrayUnion(ids.toList()),
      }, SetOptions(merge: true));

  Future<void> removeFavorites(String userId, Iterable<String> ids) =>
      _userDocument(userId).set({
        'favList': FieldValue.arrayRemove(ids.toList()),
      }, SetOptions(merge: true));

  /// Writes only the lines in [changes], so that two phones do not overwrite
  /// each other. Null removes a line.
  Future<void> changeBag(String userId, Map<String, BagLine?> changes) async {
    // An empty map would replace the whole bag, even with merge.
    if (changes.isEmpty) return;
    await _userDocument(userId).set({
      'bag': {
        for (final MapEntry(:key, :value) in changes.entries)
          key: value?.toMap() ?? FieldValue.delete(),
      },
    }, SetOptions(merge: true));
  }

  /// The catalog, now and after every change. Starts with the copy on this
  /// phone when there is one.
  Stream<Catalog> watchProducts() => _firestore
      .collection('products')
      .snapshots(includeMetadataChanges: true)
      .map(
        (snapshot) => (
          products: [
            for (final document in snapshot.docs)
              ProductModel.fromJson({...document.data(), 'id': document.id}),
          ],
          fromCache: snapshot.metadata.isFromCache,
        ),
      );
}
