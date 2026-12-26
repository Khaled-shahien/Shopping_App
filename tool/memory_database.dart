import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:shopping_app/core/firebase/firebase_db.dart';
import 'package:shopping_app/feature/authentication/models/user_model.dart';
import 'package:shopping_app/feature/cart/model/bag_line.dart';
import 'package:shopping_app/feature/home_screen/model/product_model.dart';

/// The same behavior as [FirebaseDataBase] without Firebase, for the demo
/// entry point and the tests. Everything is lost when the app closes.
class MemoryDatabase implements FirebaseDataBase {
  MemoryDatabase({
    this._products = const [],
    this.acceptAnyone = false,
    this.delay = Duration.zero,
  });

  /// Creates an account for every new email that signs in.
  final bool acceptAnyone;

  /// How long an answer about the account takes.
  Duration delay;

  /// Thrown by every request while it is set.
  Object? error;

  /// Ends the stream of a document while it is set.
  Object? documentError;

  /// While true, writes show on this phone but do not reach the server, so
  /// their futures do not complete.
  bool offline = false;

  /// While true, the documents of accounts are still on their way.
  bool documentsWait = false;

  /// The documents, by account id.
  final Map<String, UserModel> users = {};
  final Map<String, String> _passwords = {};
  final List<String> calls = [];

  UserModel? _current;
  List<ProductModel> _products;

  final _accounts = StreamController<UserModel?>.broadcast();
  final _documents = StreamController<String>.broadcast();
  final _catalog = StreamController<void>.broadcast();
  final _whenOnline = <Completer<void>>[];

  List<ProductModel> get products => _products;
  set products(List<ProductModel> products) {
    _products = products;
    _catalog.add(null);
  }

  void goOnline() {
    offline = false;
    for (final waiting in _whenOnline) {
      waiting.complete();
    }
    _whenOnline.clear();
    _catalog.add(null);
  }

  void sendDocuments() {
    documentsWait = false;
    users.keys.forEach(_documents.add);
  }

  /// Creates an account without signing in.
  UserModel addAccount(
    String email, {
    String name = 'Sara',
    String password = 'secret-1',
    Set<String> favorites = const {},
    List<BagLine> bag = const [],
  }) {
    _passwords[email] = password;
    final id = 'uid-${users.length + 1}';
    return users[id] = UserModel(
      id: id,
      name: name,
      email: email,
      favorites: favorites,
      bag: bag,
      isLoaded: true,
    );
  }

  Future<void> _request(String call) async {
    calls.add(call);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (error case final error?) throw error;
    if (offline) throw FirebaseException(plugin: 'auth', code: 'unavailable');
  }

  /// Like Firestore: the change shows at once, and a refusal takes it back
  /// after the future has failed.
  Future<void> _write(String userId, UserModel Function(UserModel) change) {
    final before = users[userId]!;
    users[userId] = change(before);
    _documents.add(userId);
    if (error case final error?) {
      return Future.microtask(() {
        users[userId] = before;
        Timer.run(() => _documents.add(userId));
        throw error;
      });
    }
    if (!offline) return Future.value();
    final waiting = Completer<void>();
    _whenOnline.add(waiting);
    return waiting.future;
  }

  void _setCurrent(UserModel? user) {
    _current = user == null ? null : _account(user);
    _accounts.add(_current);
  }

  UserModel _account(UserModel user) =>
      UserModel(id: user.id, name: user.name, email: user.email);

  @override
  UserModel? get currentUser => _current;

  @override
  Stream<UserModel?> accountChanges() => _accounts.stream;

  @override
  Stream<UserModel> watchUser(UserModel account) => Stream.multi((listener) {
    if (documentError case final error?) return listener.addError(error);
    final changes = _documents.stream.listen((id) {
      if (id == account.id && !documentsWait) {
        listener.add(users[id] ?? account);
      }
    });
    listener.onCancel = changes.cancel;
    if (!documentsWait) listener.add(users[account.id] ?? account);
  });

  @override
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    await _request('signUp');
    if (_passwords.containsKey(email)) {
      throw FirebaseException(plugin: 'auth', code: 'email-already-in-use');
    }
    _setCurrent(addAccount(email, name: name, password: password));
  }

  @override
  Future<void> signIn(String email, String password) async {
    await _request('signIn');
    if (acceptAnyone && !_passwords.containsKey(email)) {
      addAccount(email, name: 'Demo Shopper', password: password);
    }
    if (_passwords[email] != password) {
      throw FirebaseException(plugin: 'auth', code: 'invalid-credential');
    }
    _setCurrent(users.values.firstWhere((user) => user.email == email));
  }

  @override
  Future<void> sendPasswordReset(String email) => _request('reset:$email');

  @override
  Future<void> signOut() async {
    calls.add('signOut');
    if (error case final error?) throw error;
    _setCurrent(null);
  }

  @override
  Future<void> changeName(String userId, String name) => _write(
    userId,
    (user) => UserModel(
      id: user.id,
      name: name,
      email: user.email,
      favorites: user.favorites,
      bag: user.bag,
      isLoaded: true,
    ),
  );

  @override
  Future<void> deleteAccount(String password) async {
    await _request('deleteAccount');
    final user = _current!;
    if (_passwords[user.email] != password) {
      throw FirebaseException(plugin: 'auth', code: 'wrong-password');
    }
    users.remove(user.id);
    _passwords.remove(user.email);
    _setCurrent(null);
  }

  Future<void> _change(
    String userId, {
    Set<String> Function(Set<String>)? favorites,
    Map<String, BagLine?> bag = const {},
  }) => _write(
    userId,
    (user) => UserModel(
      id: user.id,
      name: user.name,
      email: user.email,
      favorites: favorites?.call(user.favorites) ?? user.favorites,
      bag: [
        for (final line in user.bag)
          if (bag.containsKey(line.key)) ?bag[line.key] else line,
        for (final line in bag.values.nonNulls)
          if (!user.bag.any((other) => other.key == line.key)) line,
      ],
      isLoaded: true,
    ),
  );

  @override
  Future<void> addFavorites(String userId, Iterable<String> ids) =>
      _change(userId, favorites: (saved) => {...saved, ...ids});

  @override
  Future<void> removeFavorites(String userId, Iterable<String> ids) =>
      _change(userId, favorites: (saved) => saved.difference(ids.toSet()));

  @override
  Future<void> changeBag(String userId, Map<String, BagLine?> changes) {
    if (changes.isNotEmpty) return _change(userId, bag: changes);
    // Firestore replaces the whole field when the map is empty.
    return changeBag(userId, {
      for (final line in users[userId]!.bag) line.key: null,
    });
  }

  @override
  Stream<Catalog> watchProducts() => Stream.multi((listener) {
    void answer() {
      if (error case final error?) return listener.addError(error);
      listener.add((products: _products, fromCache: offline));
    }

    final changes = _catalog.stream.listen((_) => answer());
    listener.onCancel = changes.cancel;
    answer();
  });
}
