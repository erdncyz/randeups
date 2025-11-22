import 'package:flutter/material.dart';

/// Light mode color palette
class LightColors {
  // Primary Colors
  static const primary =
      Color(0xFF4F46E5); // Indigo - darker for better contrast
  static const primaryLight = Color(0xFF6366F1);
  static const primaryDark = Color(0xFF4338CA);

  // Secondary Colors
  static const secondary = Color(0xFF8B5CF6); // Purple
  static const secondaryLight = Color(0xFFA78BFA);
  static const secondaryDark = Color(0xFF7C3AED);

  // Accent Colors
  static const accent = Color(0xFFEC4899); // Pink
  static const accentLight = Color(0xFFF472B6);

  // Neutral Colors
  static const background = Color(0xFFE8E8EA); // Daha koyu gri ton
  static const surface = Color(0xFFFFFFFF);
  static const surfaceVariant = Color(0xFFF5F5F5);

  // Text Colors
  static const textPrimary = Color(0xFF1F2937);
  static const textSecondary = Color(0xFF6B7280);
  static const textTertiary = Color(0xFF9CA3AF);

  // Semantic Colors
  static const success = Color(0xFF059669); // Darker green for better contrast
  static const warning = Color(0xFFD97706); // Darker amber for better contrast
  static const error = Color(0xFFDC2626); // Darker red for better contrast
  static const info = Color(0xFF2563EB); // Darker blue for better contrast

  // Border Colors
  static const border = Color(0xFFE5E7EB);
  static const borderLight = Color(0xFFF3F4F6);
}

/// Dark mode color palette
class DarkColors {
  // Primary Colors
  static const primary =
      Color(0xFF6366F1); // Adjusted for better contrast with light text
  static const primaryLight = Color(0xFF818CF8);
  static const primaryDark = Color(0xFF4F46E5);

  // Secondary Colors
  static const secondary = Color(0xFFA78BFA);
  static const secondaryLight = Color(0xFFC4B5FD);
  static const secondaryDark = Color(0xFF8B5CF6);

  // Accent Colors
  static const accent = Color(0xFFF472B6);
  static const accentLight = Color(0xFFF9A8D4);

  // Neutral Colors
  static const background = Color(0xFF0F172A);
  static const surface = Color(0xFF1E293B);
  static const surfaceVariant = Color(0xFF334155);

  // Text Colors
  static const textPrimary = Color(0xFFF1F5F9);
  static const textSecondary = Color(0xFFCBD5E1);
  static const textTertiary = Color(0xFF94A3B8);

  // Semantic Colors
  static const success = Color(0xFF34D399);
  static const warning = Color(0xFFFBBF24);
  static const error = Color(0xFFF87171);
  static const info = Color(0xFF60A5FA);

  // Border Colors
  static const border = Color(0xFF475569);
  static const borderLight = Color(0xFF334155);
}

/// App color scheme that adapts to theme mode
class AppColors {
  final bool isDark;

  const AppColors({required this.isDark});

  // Primary Colors
  Color get primary => isDark ? DarkColors.primary : LightColors.primary;
  Color get primaryLight =>
      isDark ? DarkColors.primaryLight : LightColors.primaryLight;
  Color get primaryDark =>
      isDark ? DarkColors.primaryDark : LightColors.primaryDark;

  // Secondary Colors
  Color get secondary => isDark ? DarkColors.secondary : LightColors.secondary;
  Color get secondaryLight =>
      isDark ? DarkColors.secondaryLight : LightColors.secondaryLight;
  Color get secondaryDark =>
      isDark ? DarkColors.secondaryDark : LightColors.secondaryDark;

  // Accent Colors
  Color get accent => isDark ? DarkColors.accent : LightColors.accent;
  Color get accentLight =>
      isDark ? DarkColors.accentLight : LightColors.accentLight;

  // Neutral Colors
  Color get background =>
      isDark ? DarkColors.background : LightColors.background;
  Color get surface => isDark ? DarkColors.surface : LightColors.surface;
  Color get surfaceVariant =>
      isDark ? DarkColors.surfaceVariant : LightColors.surfaceVariant;

  // Text Colors
  Color get textPrimary =>
      isDark ? DarkColors.textPrimary : LightColors.textPrimary;
  Color get textSecondary =>
      isDark ? DarkColors.textSecondary : LightColors.textSecondary;
  Color get textTertiary =>
      isDark ? DarkColors.textTertiary : LightColors.textTertiary;

  // Semantic Colors
  Color get success => isDark ? DarkColors.success : LightColors.success;
  Color get warning => isDark ? DarkColors.warning : LightColors.warning;
  Color get error => isDark ? DarkColors.error : LightColors.error;
  Color get info => isDark ? DarkColors.info : LightColors.info;

  // Border Colors
  Color get border => isDark ? DarkColors.border : LightColors.border;
  Color get borderLight =>
      isDark ? DarkColors.borderLight : LightColors.borderLight;
}
