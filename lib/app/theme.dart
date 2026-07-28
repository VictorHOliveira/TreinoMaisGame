import 'package:flutter/material.dart';
import 'package:treino_mais/services/theme_service.dart';

class AppColors {
  AppColors._();

  static AppThemeConfig _config = AppThemeConfig.themes[0];

  static void setConfig(AppThemeConfig config) => _config = config;

  static Color get fundo => _config.fundo;
  static Color get primaria => _config.primaria;
  static Color get card => _config.card;
  static Color get textPrimary => _config.textPrimary;
  static Color get textSecondary => _config.textSecondary;
  static Color get divider => _config.divider;

  static const Color sucesso = Color(0xFF4CAF50);
  static const Color aviso = Color(0xFFFF9800);
  static const Color erro = Color(0xFFFF6B6B);
  static const Color ouro = Color(0xFFFFD700);
  static const Color gems = Color(0xFF9C27B0);
  static const Color streak = Color(0xFFFF6B35);
  static const Color pe = Color(0xFF00E676);

  static const Map<String, Color> nivelCores = {
    'iniciante': Color(0xFF4CAF50),
    'intermediario': Color(0xFFFF9800),
    'avancado': Color(0xFFFF6B6B),
  };

  static const Map<String, Color> atributosCores = {
    'forca': Color(0xFFFF6B6B),
    'vigor': Color(0xFF4CAF50),
    'agilidade': Color(0xFF2196F3),
  };

  static const Map<String, Color> muscleColors = {
    'Peito': Color(0xFFE91E63),
    'Costas': Color(0xFF2196F3),
    'Dorsais': Color(0xFF2196F3),
    'Quadriceps': Color(0xFF4CAF50),
    'Isquiotibiais': Color(0xFF8BC34A),
    'Panturrilhas': Color(0xFF689F38),
    'Ombros': Color(0xFFFF9800),
    'Biceps': Color(0xFFF44336),
    'Triceps': Color(0xFFE91E63),
    'Abdominais': Color(0xFF9C27B0),
    'Gluteos': Color(0xFFE040FB),
    'Antebracos': Color(0xFF607D8B),
    'Trapezio': Color(0xFF2196F3),
    'Pescoco': Color(0xFF795548),
  };
}

class AppTheme {
  AppTheme._();

  static ThemeData fromConfig(AppThemeConfig config) {
    return ThemeData(
      brightness: config.brightness,
      scaffoldBackgroundColor: config.fundo,
      primaryColor: config.primaria,
      colorScheme: ColorScheme.fromSeed(
        seedColor: config.primaria,
        brightness: config.brightness,
        primary: config.primaria,
        surface: config.card,
      ),
      cardColor: config.card,
      dividerColor: config.divider,
      appBarTheme: AppBarTheme(
        backgroundColor: config.fundo,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: config.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: IconThemeData(color: config.textPrimary),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: config.fundo,
        selectedItemColor: config.primaria,
        unselectedItemColor: config.textSecondary,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: config.primaria,
          foregroundColor: config.textPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: config.card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: config.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: config.primaria, width: 2),
        ),
        labelStyle: TextStyle(color: config.textSecondary),
        hintStyle: TextStyle(color: config.textSecondary),
      ),
      textTheme: TextTheme(
        headlineLarge: TextStyle(color: config.textPrimary, fontWeight: FontWeight.bold),
        headlineMedium: TextStyle(color: config.textPrimary, fontWeight: FontWeight.bold),
        headlineSmall: TextStyle(color: config.textPrimary, fontWeight: FontWeight.w600),
        titleLarge: TextStyle(color: config.textPrimary, fontWeight: FontWeight.w600),
        titleMedium: TextStyle(color: config.textPrimary),
        bodyLarge: TextStyle(color: config.textPrimary),
        bodyMedium: TextStyle(color: config.textSecondary),
        bodySmall: TextStyle(color: config.textSecondary),
        labelLarge: TextStyle(color: config.textPrimary, fontWeight: FontWeight.w600),
      ),
    );
  }

  static ThemeData get darkTheme => fromConfig(AppThemeConfig.themes[0]);
}
