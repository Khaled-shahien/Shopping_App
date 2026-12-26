import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopping_app/core/storage/json_store.dart';

void main() {
  test('values survive a restart of the app', () async {
    SharedPreferences.setMockInitialValues({});
    final store = await JsonStore.open();
    await store.write('ids', ['a', 'b']);
    await store.write('theme', 'dark');

    final reopened = await JsonStore.open();
    expect(reopened.readList<String>('ids'), ['a', 'b']);
    expect(reopened.read('theme'), 'dark');
  });

  test('a damaged value reads as nothing', () {
    final store = MemoryStore({'ids': '["a", 3', 'mixed': '["a", 3, null]'});

    expect(store.read('ids'), isNull);
    expect(store.readList<String>('ids'), isEmpty);
    expect(store.readList<String>('mixed'), ['a']);
    expect(store.readList<String>('missing'), isEmpty);
  });

  test('nothing to keep removes the key', () async {
    final store = MemoryStore();
    await store.write('ids', ['a']);
    await store.write('ids', <String>[]);

    expect(store.values, isEmpty);
  });
}
