import 'package:material_ui/material_ui.dart';

/// TORO TORO brand colors, taken from the copper line-art logo on black.
const Color kCopper = Color(0xFFB8804F);
const Color kCharcoal = Color(0xFF0E0E0E);
const Color kCharcoalLight = Color(0xFF1A1A1A);
const Color kCream = Color(0xFFF3ECE4);

/// Dark theme seeded from the brand copper, with charcoal surfaces like the logo.
final ThemeData toroTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: kCopper,
    brightness: Brightness.dark,
    primary: kCopper,
    surface: kCharcoal,
    onSurface: kCream,
  ),
  scaffoldBackgroundColor: kCharcoal,
  appBarTheme: const AppBarTheme(
    backgroundColor: kCharcoal,
    foregroundColor: kCream,
    centerTitle: true,
    elevation: 0,
  ),
  navigationBarTheme: NavigationBarThemeData(
    backgroundColor: kCharcoalLight,
    indicatorColor: kCopper.withValues(alpha: 0.25),
    iconTheme: WidgetStateProperty.resolveWith(
      (states) => IconThemeData(
        color: states.contains(WidgetState.selected)
            ? kCopper
            : kCream.withValues(alpha: 0.7),
      ),
    ),
  ),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: kCopper,
    foregroundColor: kCharcoal,
  ),
);
