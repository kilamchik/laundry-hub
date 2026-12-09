import 'package:material_ui/material_ui.dart';

/// Єдина дизайн-система: палітра, відступи, радіуси, стиль полів.
abstract final class AppTheme {
  static const double gap = 16;
  static const double radius = 12;
  static const Color free = Color(0xFF2E7D32);
  static const Color busy = Color(0xFFEF6C00);

  static ThemeData get light =>
      ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo));

  /// Спільне оформлення для всіх полів вводу.
  static InputDecoration input(
    String label,
    IconData icon, {
    String? errorText,
  }) {
    return InputDecoration(
      labelText: label,
      errorText: errorText,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(radius)),
    );
  }
}
