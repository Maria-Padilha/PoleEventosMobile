import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.bgColor,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.verde,
        brightness: Brightness.light,
        primary: AppColors.verdeClara,
        secondary: AppColors.verde,
        error: AppColors.errorLight,
      ),
      fontFamily: 'Roboto',
      inputDecorationTheme: _inputDecorationTheme(Brightness.light),
      elevatedButtonTheme: _buttonTheme(),
    );
  }

  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBgColor,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.verde,
        brightness: Brightness.dark,
        primary: AppColors.verde,
        secondary: AppColors.verdeClara,
        error: AppColors.errorDark,
      ),
      fontFamily: 'Roboto',
      inputDecorationTheme: _inputDecorationTheme(Brightness.dark),
      elevatedButtonTheme: _buttonTheme(),
    );
  }

  static InputDecorationTheme _inputDecorationTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    return InputDecorationTheme(
      filled: true,
      fillColor: isDark ? AppColors.inputDark : AppColors.inputLight,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      hintStyle: TextStyle(
        color: isDark
            ? AppColors.darkTextColorSecondary
            : AppColors.textColorSecondary,
      ),
      prefixIconColor: isDark ? Colors.white70 : AppColors.textColorSecondary,
      suffixIconColor: isDark ? Colors.white70 : AppColors.textColorSecondary,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: AppColors.verde.withValues(alpha: 0.22),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: AppColors.verde,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: isDark ? AppColors.errorDark : AppColors.errorLight,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: isDark ? AppColors.errorDark : AppColors.errorLight,
          width: 1.5,
        ),
      ),
    );
  }

  static ElevatedButtonThemeData _buttonTheme() {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.verdeClara,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(double.infinity, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}