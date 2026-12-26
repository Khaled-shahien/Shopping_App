import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Serif for titles, as in a fashion magazine.
const displayFont = 'Bodoni Moda';
const _textFont = 'DM Sans';

/// The ink of the brand, behind the mascot in both themes.
const brandInk = Color(0xFF1E1E1E);

/// Colors that Material has no name for.
@immutable
class ShopColors extends ThemeExtension<ShopColors> {
  const ShopColors({required this.photo, required this.heart});

  /// Behind product photos. Most of them have a white background, which is
  /// multiplied with this color, so they never glare in the dark theme.
  final Color photo;
  final Color heart;

  static ShopColors of(BuildContext context) =>
      Theme.of(context).extension<ShopColors>()!;

  @override
  ShopColors copyWith({Color? photo, Color? heart}) =>
      ShopColors(photo: photo ?? this.photo, heart: heart ?? this.heart);

  @override
  ShopColors lerp(ShopColors? other, double t) => ShopColors(
    photo: Color.lerp(photo, other?.photo, t)!,
    heart: Color.lerp(heart, other?.heart, t)!,
  );
}

const _light = ColorScheme(
  brightness: Brightness.light,
  primary: brandInk,
  onPrimary: Colors.white,
  primaryContainer: Color(0xFFE6E1D9),
  onPrimaryContainer: brandInk,
  secondary: Color(0xFF5C564E),
  onSecondary: Colors.white,
  secondaryContainer: Color(0xFFE6E1D9),
  onSecondaryContainer: brandInk,
  tertiary: Color(0xFFB3271E),
  onTertiary: Colors.white,
  error: Color(0xFFB3271E),
  onError: Colors.white,
  surface: Color(0xFFF7F5F2),
  onSurface: brandInk,
  onSurfaceVariant: Color(0xFF5C564E),
  surfaceContainerLowest: Colors.white,
  surfaceContainerLow: Colors.white,
  surfaceContainer: Color(0xFFF0ECE6),
  surfaceContainerHigh: Color(0xFFEBE6DF),
  surfaceContainerHighest: Color(0xFFE3DDD4),
  outline: Color(0xFF857E74),
  outlineVariant: Color(0xFFD8D1C6),
  inverseSurface: Color(0xFF2E2B28),
  onInverseSurface: Color(0xFFF5F2ED),
  inversePrimary: Color(0xFFF3EFE9),
);

const _dark = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFFF3EFE9),
  onPrimary: brandInk,
  primaryContainer: Color(0xFF3A3733),
  onPrimaryContainer: Color(0xFFF3EFE9),
  secondary: Color(0xFFC3BCB1),
  onSecondary: brandInk,
  secondaryContainer: Color(0xFF3A3733),
  onSecondaryContainer: Color(0xFFF3EFE9),
  tertiary: Color(0xFFFFB4A9),
  onTertiary: Color(0xFF5F1410),
  error: Color(0xFFFFB4A9),
  onError: Color(0xFF5F1410),
  surface: Color(0xFF141312),
  onSurface: Color(0xFFF3EFE9),
  onSurfaceVariant: Color(0xFFC3BCB1),
  surfaceContainerLowest: Color(0xFF0F0E0D),
  surfaceContainerLow: Color(0xFF1D1B19),
  surfaceContainer: Color(0xFF22201D),
  surfaceContainerHigh: Color(0xFF2B2825),
  surfaceContainerHighest: Color(0xFF36322E),
  outline: Color(0xFF958D82),
  outlineVariant: Color(0xFF443F39),
  inverseSurface: Color(0xFFF3EFE9),
  onInverseSurface: brandInk,
  inversePrimary: brandInk,
);

ThemeData buildAppTheme([Brightness brightness = Brightness.light]) {
  final isDark = brightness == Brightness.dark;
  final scheme = isDark ? _dark : _light;
  final base = ThemeData(colorScheme: scheme, fontFamily: _textFont);
  TextStyle? display(TextStyle? style, {double? size}) => style?.copyWith(
    fontFamily: displayFont,
    fontWeight: FontWeight.w700,
    fontSize: size,
    height: 1.15,
  );
  final text = base.textTheme.copyWith(
    displaySmall: display(base.textTheme.displaySmall),
    headlineLarge: display(base.textTheme.headlineLarge),
    headlineMedium: display(base.textTheme.headlineMedium),
    headlineSmall: display(base.textTheme.headlineSmall),
    titleLarge: display(base.textTheme.titleLarge, size: 21),
    titleMedium: base.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w700,
    ),
    labelLarge: base.textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w700,
    ),
  );
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );
  const buttonSize = Size(64, 52);
  final buttonText = text.labelLarge?.copyWith(fontSize: 16);

  return base.copyWith(
    textTheme: text,
    scaffoldBackgroundColor: scheme.surface,
    extensions: [
      ShopColors(
        photo: isDark ? const Color(0xFFE4DFD7) : Colors.white,
        heart: isDark ? const Color(0xFFB3271E) : scheme.tertiary,
      ),
    ],
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: text.titleLarge?.copyWith(color: scheme.onSurface),
      systemOverlayStyle: isDark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: scheme.surfaceContainerLow,
      contentPadding: const EdgeInsets.all(18),
      border: border(scheme.outline),
      enabledBorder: border(scheme.outlineVariant),
      focusedBorder: border(scheme.primary, 2),
      errorBorder: border(scheme.error),
      focusedErrorBorder: border(scheme.error, 2),
      errorMaxLines: 3,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: buttonSize,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: buttonSize,
        textStyle: buttonText,
        side: BorderSide(color: scheme.outline),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      selectedColor: scheme.primary,
      side: BorderSide(color: scheme.outlineVariant),
      shape: const StadiumBorder(),
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      labelStyle: text.labelLarge?.copyWith(
        color: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.onPrimary
              : scheme.onSurface,
        ),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surface,
      modalBackgroundColor: scheme.surface,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 560),
    ),
    dialogTheme: DialogThemeData(backgroundColor: scheme.surfaceContainer),
  );
}
