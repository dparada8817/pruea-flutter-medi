import 'package:flutter/material.dart';

class AppTheme {
  static const _primaryColor = Color(0xFF1565C0);
  static const _secondaryColor = Color(0xFF00897B);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _primaryColor,
        secondary: _secondaryColor,
        brightness: Brightness.light,
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
      ),
      cardTheme: CardTheme(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        elevation: 4,
      ),
    );
  }

  static Color statusColor(String status) {
    switch (status) {
      case 'agendada':
        return Colors.blue;
      case 'confirmada':
        return Colors.green;
      case 'enCurso':
        return Colors.orange;
      case 'completada':
        return Colors.teal;
      case 'cancelada':
        return Colors.red;
      case 'noAsistio':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  static Color slotTypeColor(String type) {
    switch (type) {
      case 'temprana':
        return Colors.blue.shade300;
      case 'regular':
        return Colors.green.shade400;
      case 'premium':
        return Colors.orange.shade400;
      default:
        return Colors.grey;
    }
  }
}
