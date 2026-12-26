import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_app/core/widget/product_image.dart';

/// Real fonts, so that sizes are those of the app, and no network pictures.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final (family, files) in [
    ('Bodoni Moda', ['BodoniModa-Bold', 'BodoniModa-Black']),
    ('DM Sans', ['DMSans-Regular', 'DMSans-Medium', 'DMSans-Bold']),
  ]) {
    final loader = FontLoader(family);
    for (final file in files) {
      final bytes = File('assets/fonts/$file.ttf').readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }
  ProductImage.debugBuilder = (_) => const SizedBox.expand();
  await testMain();
}
