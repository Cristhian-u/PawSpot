import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const Color forest = Color(0xFF285C4A);
  static const Color sage = Color(0xFFDCEFE3);
  static const Color canvas = Color(0xFFF7FAF7);

  static final ThemeData light = _buildLightTheme();

  static ThemeData _buildLightTheme() {
    final colors = ColorScheme.fromSeed(
      seedColor: forest,
      brightness: Brightness.light,
      surface: canvas,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      scaffoldBackgroundColor: canvas,
      appBarTheme: const AppBarTheme(
        backgroundColor: canvas,
        foregroundColor: forest,
        centerTitle: false,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: sage,
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(fontWeight: FontWeight.w800, color: forest),
        titleLarge: TextStyle(fontWeight: FontWeight.w700, color: forest),
        titleMedium: TextStyle(fontWeight: FontWeight.w700, color: forest),
      ),
    );
  }
}
