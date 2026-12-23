import 'package:flutter/material.dart';

import '../color_manager/color_manager.dart';

/// The single light theme of the app. Screens read colors and text styles
/// from here instead of deriving font sizes from the screen width.
ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: ColorManager.darkGray,
    dynamicSchemeVariant: DynamicSchemeVariant.monochrome,
  ).copyWith(primary: ColorManager.darkGray, surface: Colors.white);

  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: ColorManager.darkGray,
      surfaceTintColor: Colors.transparent,
      centerTitle: true,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: ColorManager.backgroundColorTextField,
      contentPadding: const EdgeInsets.all(20),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide.none,
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
