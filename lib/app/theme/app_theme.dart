import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const brand = Color(0xFF2A8178);
  static const canvas = Color(0xFFF7F8F5);

  static final light = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: brand, surface: canvas),
    scaffoldBackgroundColor: canvas,
  );
}
