/// Profile document stored in Firestore under `users/{id}`.
///
/// Passwords are handled only by Firebase Authentication and are never part
/// of this model or the Firestore document.
class UserModel {
  final String id;
  final String name;
  final String email;
  final List<String> favList;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.favList,
  });

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'email': email, 'favList': favList};
  }

  /// Unknown keys are ignored, including a `password` field that older
  /// versions of the app wrote to Firestore.
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      favList: List<String>.from(map['favList'] ?? []),
    );
  }

  UserModel copyWith({List<String>? favList}) {
    return UserModel(
      id: id,
      name: name,
      email: email,
      favList: favList ?? this.favList,
    );
  }
}
