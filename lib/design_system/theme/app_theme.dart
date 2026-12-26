import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_typography.dart';
import '../tokens/app_spacing.dart';

/// Centralized theme system for the application
/// Provides consistent light and dark theme configurations using design tokens
class AppTheme {
  static const _transitions = PageTransitionsTheme(builders: {
    TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
    TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
    TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
    TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
  });

  /// Light theme configuration
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: AppTypography.fontFamily,
      pageTransitionsTheme: _transitions,
      
      // Color Scheme
      colorScheme: ColorScheme.light(
        primary: LightColors.primary,
        primaryContainer: LightColors.primaryLight,
        secondary: LightColors.secondary,
        secondaryContainer: LightColors.secondaryLight,
        tertiary: LightColors.accent,
        tertiaryContainer: LightColors.accentLight,
        surface: LightColors.surface,
        surfaceContainerHighest: LightColors.surfaceVariant,
        error: LightColors.error,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: LightColors.textPrimary,
        onSurfaceVariant: LightColors.textSecondary,
        onError: Colors.white,
        outline: LightColors.border,
        outlineVariant: LightColors.borderLight,
      ),
      
      // Scaffold
      scaffoldBackgroundColor: LightColors.background,
      
      // App Bar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: LightColors.surface,
        foregroundColor: LightColors.textPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: AppTypography.headingMedium.copyWith(
          color: LightColors.textPrimary,
        ),
        iconTheme: const IconThemeData(
          color: LightColors.textPrimary,
        ),
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
      ),
      
      // Card Theme
      cardTheme: CardThemeData(
        color: LightColors.surface,
        elevation: 0,
        shadowColor: Colors.black.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(
            color: LightColors.border,
            width: 1,
          ),
        ),
        margin: const EdgeInsets.all(AppSpacing.sm),
      ),
      
      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: LightColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxl,
            vertical: AppSpacing.lg,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: AppTypography.labelLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
          minimumSize: const Size(0, 56),
        ),
      ),
      
      // Text Button Theme
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: LightColors.primary,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          textStyle: AppTypography.labelLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      
      // Outlined Button Theme
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: LightColors.primary,
          side: const BorderSide(
            color: LightColors.primary,
            width: 1.5,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxl,
            vertical: AppSpacing.lg,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: AppTypography.labelLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
          minimumSize: const Size(0, 56),
        ),
      ),
      
      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        fillColor: Colors.transparent,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: LightColors.border,
            width: 1.5,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: LightColors.border,
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: LightColors.primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: LightColors.error,
            width: 1.5,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: LightColors.error,
            width: 2,
          ),
        ),
        labelStyle: AppTypography.bodyMedium.copyWith(
          color: LightColors.textSecondary,
        ),
        hintStyle: AppTypography.bodyMedium.copyWith(
          color: LightColors.textTertiary,
        ),
        errorStyle: AppTypography.bodySmall.copyWith(
          color: LightColors.error,
        ),
        floatingLabelStyle: AppTypography.bodySmall.copyWith(
          color: LightColors.primary,
        ),
      ),
      
      // Icon Theme
      iconTheme: const IconThemeData(
        color: LightColors.textPrimary,
        size: 24,
      ),
      
      // Divider Theme
      dividerTheme: const DividerThemeData(
        color: LightColors.border,
        thickness: 1,
        space: 1,
      ),
      
      // Bottom Navigation Bar Theme
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: LightColors.surface,
        selectedItemColor: LightColors.primary,
        unselectedItemColor: LightColors.textTertiary,
        selectedLabelStyle: AppTypography.labelSmall,
        unselectedLabelStyle: AppTypography.labelSmall,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      
      // Text Theme
      textTheme: TextTheme(
        displayLarge: AppTypography.displayLarge.copyWith(
          color: LightColors.textPrimary,
        ),
        displayMedium: AppTypography.displayMedium.copyWith(
          color: LightColors.textPrimary,
        ),
        displaySmall: AppTypography.displaySmall.copyWith(
          color: LightColors.textPrimary,
        ),
        headlineLarge: AppTypography.headingLarge.copyWith(
          color: LightColors.textPrimary,
        ),
        headlineMedium: AppTypography.headingMedium.copyWith(
          color: LightColors.textPrimary,
        ),
        headlineSmall: AppTypography.headingSmall.copyWith(
          color: LightColors.textPrimary,
        ),
        bodyLarge: AppTypography.bodyLarge.copyWith(
          color: LightColors.textPrimary,
        ),
        bodyMedium: AppTypography.bodyMedium.copyWith(
          color: LightColors.textSecondary,
        ),
        bodySmall: AppTypography.bodySmall.copyWith(
          color: LightColors.textTertiary,
        ),
        labelLarge: AppTypography.labelLarge.copyWith(
          color: LightColors.textPrimary,
        ),
        labelMedium: AppTypography.labelMedium.copyWith(
          color: LightColors.textSecondary,
        ),
        labelSmall: AppTypography.labelSmall.copyWith(
          color: LightColors.textTertiary,
        ),
      ),
      
      // Chip Theme
      chipTheme: ChipThemeData(
        backgroundColor: LightColors.surfaceVariant,
        selectedColor: LightColors.primary,
        labelStyle: AppTypography.labelMedium.copyWith(
          color: LightColors.textPrimary,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      
      // Dialog Theme
      dialogTheme: DialogThemeData(
        backgroundColor: LightColors.surface,
        elevation: 8,
        shadowColor: Colors.black.withValues(alpha: 0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        titleTextStyle: AppTypography.headingMedium.copyWith(
          color: LightColors.textPrimary,
        ),
        contentTextStyle: AppTypography.bodyMedium.copyWith(
          color: LightColors.textSecondary,
        ),
      ),
      
      // Snackbar Theme
      snackBarTheme: SnackBarThemeData(
        backgroundColor: LightColors.surface,
        contentTextStyle: AppTypography.bodyMedium.copyWith(
          color: LightColors.textPrimary,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 4,
      ),
      
      // Progress Indicator Theme
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: LightColors.primary,
        linearTrackColor: LightColors.borderLight,
        circularTrackColor: LightColors.borderLight,
      ),
      
      // Switch Theme
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.white;
          }
          return LightColors.textTertiary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return LightColors.primary;
          }
          return LightColors.borderLight;
        }),
      ),
    );
  }
  
  /// Dark theme configuration
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: AppTypography.fontFamily,
      pageTransitionsTheme: _transitions,
      
      // Color Scheme
      colorScheme: ColorScheme.dark(
        primary: DarkColors.primary,
        primaryContainer: DarkColors.primaryLight,
        secondary: DarkColors.secondary,
        secondaryContainer: DarkColors.secondaryLight,
        tertiary: DarkColors.accent,
        tertiaryContainer: DarkColors.accentLight,
        surface: DarkColors.surface,
        surfaceContainerHighest: DarkColors.surfaceVariant,
        error: DarkColors.error,
        onPrimary: DarkColors.textPrimary,
        onSecondary: DarkColors.textPrimary,
        onSurface: DarkColors.textPrimary,
        onSurfaceVariant: DarkColors.textSecondary,
        onError: DarkColors.background,
        outline: DarkColors.border,
        outlineVariant: DarkColors.borderLight,
      ),
      
      // Scaffold
      scaffoldBackgroundColor: DarkColors.background,
      
      // App Bar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: DarkColors.surface,
        foregroundColor: DarkColors.textPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: AppTypography.headingMedium.copyWith(
          color: DarkColors.textPrimary,
        ),
        iconTheme: const IconThemeData(
          color: DarkColors.textPrimary,
        ),
        systemOverlayStyle: SystemUiOverlayStyle.light,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
      ),
      
      // Card Theme
      cardTheme: CardThemeData(
        color: DarkColors.surface,
        elevation: 0,
        shadowColor: Colors.black.withValues(alpha: 0.3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(
            color: DarkColors.border,
            width: 1,
          ),
        ),
        margin: const EdgeInsets.all(AppSpacing.sm),
      ),
      
      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: DarkColors.primary,
          foregroundColor: DarkColors.textPrimary,
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxl,
            vertical: AppSpacing.lg,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: AppTypography.labelLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
          minimumSize: const Size(0, 56),
        ),
      ),
      
      // Text Button Theme
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: DarkColors.primaryLight,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          textStyle: AppTypography.labelLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      
      // Outlined Button Theme
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: DarkColors.primaryLight,
          side: const BorderSide(
            color: DarkColors.primaryLight,
            width: 1.5,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxl,
            vertical: AppSpacing.lg,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: AppTypography.labelLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
          minimumSize: const Size(0, 56),
        ),
      ),
      
      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        fillColor: Colors.transparent,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: DarkColors.border,
            width: 1.5,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: DarkColors.border,
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: DarkColors.primaryLight,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: DarkColors.error,
            width: 1.5,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: DarkColors.error,
            width: 2,
          ),
        ),
        labelStyle: AppTypography.bodyMedium.copyWith(
          color: DarkColors.textSecondary,
        ),
        hintStyle: AppTypography.bodyMedium.copyWith(
          color: DarkColors.textTertiary,
        ),
        errorStyle: AppTypography.bodySmall.copyWith(
          color: DarkColors.error,
        ),
        floatingLabelStyle: AppTypography.bodySmall.copyWith(
          color: DarkColors.primary,
        ),
      ),
      
      // Icon Theme
      iconTheme: const IconThemeData(
        color: DarkColors.textPrimary,
        size: 24,
      ),
      
      // Divider Theme
      dividerTheme: const DividerThemeData(
        color: DarkColors.border,
        thickness: 1,
        space: 1,
      ),
      
      // Bottom Navigation Bar Theme
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: DarkColors.surface,
        selectedItemColor: DarkColors.primaryLight,
        unselectedItemColor: DarkColors.textTertiary,
        selectedLabelStyle: AppTypography.labelSmall,
        unselectedLabelStyle: AppTypography.labelSmall,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      
      // Text Theme
      textTheme: TextTheme(
        displayLarge: AppTypography.displayLarge.copyWith(
          color: DarkColors.textPrimary,
        ),
        displayMedium: AppTypography.displayMedium.copyWith(
          color: DarkColors.textPrimary,
        ),
        displaySmall: AppTypography.displaySmall.copyWith(
          color: DarkColors.textPrimary,
        ),
        headlineLarge: AppTypography.headingLarge.copyWith(
          color: DarkColors.textPrimary,
        ),
        headlineMedium: AppTypography.headingMedium.copyWith(
          color: DarkColors.textPrimary,
        ),
        headlineSmall: AppTypography.headingSmall.copyWith(
          color: DarkColors.textPrimary,
        ),
        bodyLarge: AppTypography.bodyLarge.copyWith(
          color: DarkColors.textPrimary,
        ),
        bodyMedium: AppTypography.bodyMedium.copyWith(
          color: DarkColors.textSecondary,
        ),
        bodySmall: AppTypography.bodySmall.copyWith(
          color: DarkColors.textTertiary,
        ),
        labelLarge: AppTypography.labelLarge.copyWith(
          color: DarkColors.textPrimary,
        ),
        labelMedium: AppTypography.labelMedium.copyWith(
          color: DarkColors.textSecondary,
        ),
        labelSmall: AppTypography.labelSmall.copyWith(
          color: DarkColors.textTertiary,
        ),
      ),
      
      // Chip Theme
      chipTheme: ChipThemeData(
        backgroundColor: DarkColors.surfaceVariant,
        selectedColor: DarkColors.primary,
        labelStyle: AppTypography.labelMedium.copyWith(
          color: DarkColors.textPrimary,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      
      // Dialog Theme
      dialogTheme: DialogThemeData(
        backgroundColor: DarkColors.surface,
        elevation: 8,
        shadowColor: Colors.black.withValues(alpha: 0.4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        titleTextStyle: AppTypography.headingMedium.copyWith(
          color: DarkColors.textPrimary,
        ),
        contentTextStyle: AppTypography.bodyMedium.copyWith(
          color: DarkColors.textSecondary,
        ),
      ),
      
      // Snackbar Theme
      snackBarTheme: SnackBarThemeData(
        backgroundColor: DarkColors.surface,
        contentTextStyle: AppTypography.bodyMedium.copyWith(
          color: DarkColors.textPrimary,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 4,
      ),
      
      // Progress Indicator Theme
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: DarkColors.primaryLight,
        linearTrackColor: DarkColors.borderLight,
        circularTrackColor: DarkColors.borderLight,
      ),
      
      // Switch Theme
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return DarkColors.textPrimary;
          }
          return DarkColors.textTertiary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return DarkColors.primary;
          }
          return DarkColors.borderLight;
        }),
      ),
    );
  }
}
