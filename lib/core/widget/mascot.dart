import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The smiling bag of the app icon.
class Mascot extends StatelessWidget {
  const Mascot({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.13),
      decoration: const BoxDecoration(color: brandInk, shape: BoxShape.circle),
      child: Image.asset('assets/mascot.webp'),
    ),
  );
}
