import 'package:flutter/material.dart';
import 'package:shopping_app/core/font_licenses.dart';
import 'package:shopping_app/core/storage/json_store.dart';
import 'package:shopping_app/main.dart';

import 'demo_catalog.dart';
import 'memory_database.dart';

/// Runs the full app with a sample catalog and no Firebase project:
///
///     flutter run -t tool/demo_main.dart
///
/// Any email and any password of six or more characters can sign in. Accounts
/// are lost when the app closes; what the app keeps on the phone stays.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  runApp(
    MyApp(
      database: MemoryDatabase(
        products: demoCatalog,
        acceptAnyone: true,
        delay: const Duration(milliseconds: 500),
      ),
      store: await JsonStore.open(),
    ),
  );
}
