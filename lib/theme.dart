import 'package:material_ui/material_ui.dart';

/// TORO TORO brand colors, taken from the copper line-art logo on black.
class ToroColors {
  static const Color copper = Color(0xFFB8804F);
  static const Color black = Color(0xFF0E0E0E);
  static const Color surface = Color(0xFF1A1A1A);
  static const Color cream = Color(0xFFF3ECE4);
}

/// Dark theme seeded from the brand copper, with black surfaces like the logo.
final ThemeData toroTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: ToroColors.copper,
    brightness: Brightness.dark,
    primary: ToroColors.copper,
    surface: ToroColors.black,
    onSurface: ToroColors.cream,
  ),
  scaffoldBackgroundColor: ToroColors.black,
  appBarTheme: const AppBarTheme(
    backgroundColor: ToroColors.black,
    foregroundColor: ToroColors.cream,
    centerTitle: true,
    elevation: 0,
  ),
  navigationBarTheme: NavigationBarThemeData(
    backgroundColor: ToroColors.surface,
    indicatorColor: ToroColors.copper.withValues(alpha: 0.25),
    iconTheme: WidgetStateProperty.resolveWith(
      (states) => IconThemeData(
        color: states.contains(WidgetState.selected)
            ? ToroColors.copper
            : ToroColors.cream.withValues(alpha: 0.7),
      ),
    ),
  ),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: ToroColors.copper,
    foregroundColor: ToroColors.black,
  ),
);
