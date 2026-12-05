import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Colour palette for the whole app (dark "crypto exchange" look).
class AppPalette {
  static const Color bg = Color(0xFF0B0E14); // app background
  static const Color surface = Color(0xFF131822); // cards, inputs, nav bar
  static const Color surfaceHigh = Color(0xFF1B2230); // chips, badges, popups
  static const Color border = Color(0xFF263041);
  static const Color accent = Color(0xFF4F8CFF); // primary blue
  static const Color gold = Color(0xFFF7B731); // watchlist star
  static const Color textPrimary = Color(0xFFF2F5FA);
  static const Color textSecondary = Color(0xFF8B97AD);
}

/// App-wide font. The files are bundled in assets/fonts (see pubspec.yaml).
/// To try another font, add its files to pubspec.yaml and change this name.
const String kFontFamily = 'Manrope';

/// Equal-width digits so prices line up and do not jitter when they change.
const List<FontFeature> kTabularFigures = [FontFeature.tabularFigures()];

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppPalette.accent,
    brightness: Brightness.dark,
  ).copyWith(
    primary: AppPalette.accent,
    onPrimary: Colors.white,
    surface: AppPalette.bg,
    onSurface: AppPalette.textPrimary,
    onSurfaceVariant: AppPalette.textSecondary,
    surfaceContainerLowest: AppPalette.bg,
    surfaceContainerLow: AppPalette.surface,
    surfaceContainer: AppPalette.surface,
    surfaceContainerHigh: AppPalette.surfaceHigh,
    surfaceContainerHighest: AppPalette.surfaceHigh,
    outline: AppPalette.border,
    outlineVariant: AppPalette.border,
    error: kLoss,
  );

  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    fontFamily: kFontFamily,
  );

  return base.copyWith(
    scaffoldBackgroundColor: AppPalette.bg,
    hintColor: AppPalette.textSecondary,
    textTheme: base.textTheme.apply(
      bodyColor: AppPalette.textPrimary,
      displayColor: AppPalette.textPrimary,
    ),
    dividerTheme: const DividerThemeData(
      color: AppPalette.border,
      thickness: 0.6,
      space: 1,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppPalette.bg,
      foregroundColor: AppPalette.textPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: kFontFamily,
        fontSize: 24,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
        color: AppPalette.textPrimary,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppPalette.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: AppPalette.accent.withAlpha(45),
      elevation: 0,
      height: 68,
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppPalette.surfaceHigh,
      contentTextStyle: TextStyle(
        fontFamily: kFontFamily,
        color: AppPalette.textPrimary,
      ),
    ),
  );
}
