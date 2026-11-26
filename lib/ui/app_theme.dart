import 'package:material_ui/material_ui.dart';

/// Dark look of the whole app, with colors picked from the logo.
abstract final class AppTheme {
  static const background = Color(0xFF15120E);
  static const gold = Color(0xFFE3C27A);

  static final dark = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: gold,
      brightness: Brightness.dark,
    ).copyWith(surface: background),
    scaffoldBackgroundColor: background,
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: background,
    ),
  );
}
