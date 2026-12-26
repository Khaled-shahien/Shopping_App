import '../../cart/model/bag_line.dart';

/// The signed-in person and what the account keeps, stored in Firestore under
/// `users/{id}`.
///
/// Passwords are handled only by Firebase Authentication and are never part
/// of this model or the document.
class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.favorites = const {},
    this.bag = const [],
    this.isLoaded = false,
  });

  /// What Firebase Authentication knows ([account]) together with [document].
  /// Unknown and malformed fields are ignored.
  factory UserModel.fromMap(UserModel account, Map<String, dynamic> document) {
    final name = document['name'];
    final favorites = document['favList'];
    final bag = document['bag'];
    return UserModel(
      id: account.id,
      name: name is String && name.trim().isNotEmpty
          ? name.trim()
          : account.name,
      email: account.email,
      favorites: {if (favorites is List) ...favorites.whereType<String>()},
      bag: [
        // Firestore does not keep the order of a map.
        if (bag is Map)
          ...bag.values.map(BagLine.tryParse).nonNulls.toList()
            ..sort((a, b) => a.key.compareTo(b.key)),
      ],
      isLoaded: true,
    );
  }

  final String id;
  final String name;
  final String email;

  /// Product ids. The first versions of the app stored product names.
  final Set<String> favorites;
  final List<BagLine> bag;

  /// False while only the account is known and its document is on its way.
  /// Nothing may be written before that: Firestore would show the written part
  /// as if it were the whole document.
  final bool isLoaded;
}
