import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Small JSON values kept on the phone: the bag and favorites of someone
/// without an account, demo orders and settings.
abstract class JsonStore {
  const JsonStore();

  /// Opens the storage of the phone. When it cannot be opened the app still
  /// works, but forgets everything when it closes.
  static Future<JsonStore> open() async {
    try {
      return _PreferencesStore(await SharedPreferences.getInstance());
    } on Object {
      return MemoryStore();
    }
  }

  String? readText(String key);
  Future<void> writeText(String key, String text);
  Future<void> remove(String key);

  /// The stored value, or null when there is none or it is damaged.
  Object? read(String key) {
    try {
      final text = readText(key);
      return text == null ? null : jsonDecode(text);
    } on Object {
      return null;
    }
  }

  /// The stored list, without anything that is not of type [T].
  List<T> readList<T>(String key) => switch (read(key)) {
    final List<dynamic> list => list.whereType<T>().toList(),
    _ => <T>[],
  };

  /// Stores [value]; null or an empty list removes the key.
  Future<void> write(String key, Object? value) =>
      value == null || value is List && value.isEmpty
      ? remove(key)
      : writeText(key, jsonEncode(value));
}

class _PreferencesStore extends JsonStore {
  const _PreferencesStore(this._preferences);

  final SharedPreferences _preferences;

  @override
  String? readText(String key) => _preferences.getString(key);

  @override
  Future<void> writeText(String key, String text) =>
      _preferences.setString(key, text);

  @override
  Future<void> remove(String key) => _preferences.remove(key);
}

/// Forgets everything when the app closes. For tests and as a fallback.
class MemoryStore extends JsonStore {
  MemoryStore([Map<String, String>? values]) : values = values ?? {};

  final Map<String, String> values;

  @override
  String? readText(String key) => values[key];

  @override
  Future<void> writeText(String key, String text) async => values[key] = text;

  @override
  Future<void> remove(String key) async => values.remove(key);
}
