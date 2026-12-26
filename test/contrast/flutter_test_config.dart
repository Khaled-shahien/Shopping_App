import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shopping_app/core/widget/product_image.dart';

/// Without the fonts of the app: the letters of the test font are solid
/// blocks, so the contrast check measures the colors themselves and not the
/// smoothed edges of thin letters.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  ProductImage.debugBuilder = (_) => const SizedBox.expand();
  await testMain();
}
