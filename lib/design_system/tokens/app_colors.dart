import 'package:flutter/material.dart';

/// Light mode color palette
class LightColors {
  // Primary Colors
  static const primary = Color(0xFF0F5C4D);
  static const primaryLight = Color(0xFF2F8F78);
  static const primaryDark = Color(0xFF0A3F35);

  // Secondary Colors
  static const secondary = Color(0xFF1F5F7A);
  static const secondaryLight = Color(0xFF4E93B0);
  static const secondaryDark = Color(0xFF164659);

  // Accent Colors
  static const accent = Color(0xFFB4690E);
  static const accentLight = Color(0xFFFFC27A);

  // Neutral Colors
  static const background = Color(0xFFF5F8F6);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceVariant = Color(0xFFEAF0ED);

  // Text Colors
  static const textPrimary = Color(0xFF10201B);
  static const textSecondary = Color(0xFF4F6059);
  static const textTertiary = Color(0xFF62726B);

  // Semantic Colors
  static const success = Color(0xFF137A54);
  static const warning = Color(0xFFA85B08);
  static const error = Color(0xFFC2313F);
  static const info = Color(0xFF1F5F7A);

  // Border Colors
  static const border = Color(0xFFDFE7E3);
  static const borderLight = Color(0xFFEAF0ED);
}

/// Dark mode color palette
class DarkColors {
  // Primary Colors
  static const primary = Color(0xFF17806A);
  static const primaryLight = Color(0xFF74E6BF);
  static const primaryDark = Color(0xFF0F5C4D);

  // Secondary Colors
  static const secondary = Color(0xFF3F8FB0);
  static const secondaryLight = Color(0xFF8CCBE6);
  static const secondaryDark = Color(0xFF1F5F7A);

  // Accent Colors
  static const accent = Color(0xFFFFB866);
  static const accentLight = Color(0xFFFFD4A1);

  // Neutral Colors
  static const background = Color(0xFF0A1210);
  static const surface = Color(0xFF121D1A);
  static const surfaceVariant = Color(0xFF1B2A26);

  // Text Colors
  static const textPrimary = Color(0xFFEFF6F3);
  static const textSecondary = Color(0xFFA5B8B0);
  static const textTertiary = Color(0xFF82958D);

  // Semantic Colors
  static const success = Color(0xFF6BDDA4);
  static const warning = Color(0xFFFFC36B);
  static const error = Color(0xFFFF8A8F);
  static const info = Color(0xFF8CCBE6);

  // Border Colors
  static const border = Color(0xFF243530);
  static const borderLight = Color(0xFF1B2A26);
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
