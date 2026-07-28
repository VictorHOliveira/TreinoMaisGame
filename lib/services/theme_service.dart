import 'package:flutter/material.dart';

class AppThemeConfig {
  final String id;
  final String name;
  final IconData icon;
  final Color fundo;
  final Color primaria;
  final Color card;
  final Color textPrimary;
  final Color textSecondary;
  final Color divider;
  final Brightness brightness;

  const AppThemeConfig({
    required this.id,
    required this.name,
    required this.icon,
    required this.fundo,
    required this.primaria,
    required this.card,
    required this.textPrimary,
    required this.textSecondary,
    required this.divider,
    this.brightness = Brightness.dark,
  });

  static const List<AppThemeConfig> themes = [
    AppThemeConfig(
      id: 'dark',
      name: 'Dark',
      icon: Icons.dark_mode,
      fundo: Color(0xFF1A1A2E),
      primaria: Color(0xFF6C63FF),
      card: Color(0xFF16213E),
      textPrimary: Colors.white,
      textSecondary: Color(0xFFB0B0B0),
      divider: Color(0xFF2A2A4A),
    ),
    AppThemeConfig(
      id: 'light',
      name: 'Light',
      icon: Icons.light_mode,
      fundo: Color(0xFFF5F5F5),
      primaria: Color(0xFF3F51B5),
      card: Colors.white,
      textPrimary: Color(0xFF212121),
      textSecondary: Color(0xFF757575),
      divider: Color(0xFFE0E0E0),
      brightness: Brightness.light,
    ),
    AppThemeConfig(
      id: 'pink',
      name: 'Pink',
      icon: Icons.favorite,
      fundo: Color(0xFF2D1B2E),
      primaria: Color(0xFFE91E63),
      card: Color(0xFF3D2040),
      textPrimary: Colors.white,
      textSecondary: Color(0xFFB0B0B0),
      divider: Color(0xFF4A2A4A),
    ),
    AppThemeConfig(
      id: 'orange',
      name: 'Laranja',
      icon: Icons.local_fire_department,
      fundo: Color(0xFF1A1510),
      primaria: Color(0xFFFF6D00),
      card: Color(0xFF2A2015),
      textPrimary: Colors.white,
      textSecondary: Color(0xFFB0B0B0),
      divider: Color(0xFF3A3020),
    ),
    AppThemeConfig(
      id: 'red',
      name: 'Vermelho',
      icon: Icons.bolt,
      fundo: Color(0xFF1A0E0E),
      primaria: Color(0xFFD32F2F),
      card: Color(0xFF2A1515),
      textPrimary: Colors.white,
      textSecondary: Color(0xFFB0B0B0),
      divider: Color(0xFF3A2020),
    ),
    AppThemeConfig(
      id: 'green',
      name: 'Verde',
      icon: Icons.eco,
      fundo: Color(0xFF0E1A0E),
      primaria: Color(0xFF4CAF50),
      card: Color(0xFF152A15),
      textPrimary: Colors.white,
      textSecondary: Color(0xFFB0B0B0),
      divider: Color(0xFF203A20),
    ),
  ];

  static AppThemeConfig getById(String id) {
    return themes.firstWhere((t) => t.id == id, orElse: () => themes[0]);
  }

  ThemeData toThemeData() {
    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: fundo,
      primaryColor: primaria,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaria,
        brightness: brightness,
        primary: primaria,
        surface: card,
      ),
      cardColor: card,
      dividerColor: divider,
      appBarTheme: AppBarTheme(
        backgroundColor: fundo,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: fundo,
        selectedItemColor: primaria,
        unselectedItemColor: textSecondary,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaria,
          foregroundColor: textPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primaria, width: 2),
        ),
        labelStyle: TextStyle(color: textSecondary),
        hintStyle: TextStyle(color: textSecondary),
      ),
      textTheme: TextTheme(
        headlineLarge: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        headlineMedium: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        headlineSmall: TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
        titleLarge: TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
        titleMedium: TextStyle(color: textPrimary),
        bodyLarge: TextStyle(color: textPrimary),
        bodyMedium: TextStyle(color: textSecondary),
        bodySmall: TextStyle(color: textSecondary),
        labelLarge: TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
      ),
    );
  }
}
