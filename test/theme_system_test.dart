import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:randeups/design_system/theme/app_theme.dart';
import 'package:randeups/design_system/tokens/app_colors.dart';
import 'package:randeups/design_system/tokens/app_typography.dart';

void main() {
  group('AppTheme Tests', () {
    test('Light theme should be configured correctly', () {
      final lightTheme = AppTheme.lightTheme;

      // Verify basic properties
      expect(lightTheme.brightness, Brightness.light);
      expect(lightTheme.textTheme.bodyMedium?.fontFamily, AppTypography.fontFamily);
      expect(lightTheme.useMaterial3, true);

      // Verify color scheme
      expect(lightTheme.colorScheme.primary, LightColors.primary);
      expect(lightTheme.colorScheme.secondary, LightColors.secondary);
      expect(lightTheme.colorScheme.surface, LightColors.surface);
      expect(lightTheme.colorScheme.error, LightColors.error);

      // Verify scaffold background
      expect(lightTheme.scaffoldBackgroundColor, LightColors.background);

      // Verify app bar theme
      expect(lightTheme.appBarTheme.backgroundColor, LightColors.surface);
      expect(lightTheme.appBarTheme.foregroundColor, LightColors.textPrimary);
      expect(lightTheme.appBarTheme.elevation, 0);
    });

    test('Dark theme should be configured correctly', () {
      final darkTheme = AppTheme.darkTheme;

      // Verify basic properties
      expect(darkTheme.brightness, Brightness.dark);
      expect(darkTheme.textTheme.bodyMedium?.fontFamily, AppTypography.fontFamily);
      expect(darkTheme.useMaterial3, true);

      // Verify color scheme
      expect(darkTheme.colorScheme.primary, DarkColors.primary);
      expect(darkTheme.colorScheme.secondary, DarkColors.secondary);
      expect(darkTheme.colorScheme.surface, DarkColors.surface);
      expect(darkTheme.colorScheme.error, DarkColors.error);

      // Verify scaffold background
      expect(darkTheme.scaffoldBackgroundColor, DarkColors.background);

      // Verify app bar theme
      expect(darkTheme.appBarTheme.backgroundColor, DarkColors.surface);
      expect(darkTheme.appBarTheme.foregroundColor, DarkColors.textPrimary);
      expect(darkTheme.appBarTheme.elevation, 0);
    });

    test('Light and dark themes should have consistent structure', () {
      final lightTheme = AppTheme.lightTheme;
      final darkTheme = AppTheme.darkTheme;

      // Both themes should use the same font family
      expect(
        lightTheme.textTheme.bodyMedium?.fontFamily,
        darkTheme.textTheme.bodyMedium?.fontFamily,
      );

      // Both themes should use Material 3
      expect(lightTheme.useMaterial3, darkTheme.useMaterial3);

      // Both themes should have zero elevation on app bar
      expect(lightTheme.appBarTheme.elevation, darkTheme.appBarTheme.elevation);

      // Both themes should have the same button minimum size
      expect(
        lightTheme.elevatedButtonTheme.style?.minimumSize?.resolve({}),
        darkTheme.elevatedButtonTheme.style?.minimumSize?.resolve({}),
      );

      // Both themes should have the same input border radius
      final lightInputBorder = lightTheme.inputDecorationTheme.border as OutlineInputBorder?;
      final darkInputBorder = darkTheme.inputDecorationTheme.border as OutlineInputBorder?;
      
      expect(
        lightInputBorder?.borderRadius,
        darkInputBorder?.borderRadius,
      );
    });

    test('Button themes should have correct styling', () {
      final lightTheme = AppTheme.lightTheme;
      final darkTheme = AppTheme.darkTheme;

      // Verify elevated button minimum size
      expect(
        lightTheme.elevatedButtonTheme.style?.minimumSize?.resolve({}),
        const Size(0, 56),
      );
      expect(
        darkTheme.elevatedButtonTheme.style?.minimumSize?.resolve({}),
        const Size(0, 56),
      );

      // Verify button elevation is 0
      expect(
        lightTheme.elevatedButtonTheme.style?.elevation?.resolve({}),
        0,
      );
      expect(
        darkTheme.elevatedButtonTheme.style?.elevation?.resolve({}),
        0,
      );
    });

    test('Input decoration themes should have correct border radius', () {
      final lightTheme = AppTheme.lightTheme;
      final darkTheme = AppTheme.darkTheme;

      final lightBorder = lightTheme.inputDecorationTheme.border as OutlineInputBorder?;
      final darkBorder = darkTheme.inputDecorationTheme.border as OutlineInputBorder?;

      expect(lightBorder?.borderRadius, BorderRadius.circular(16));
      expect(darkBorder?.borderRadius, BorderRadius.circular(16));
    });

    test('Card themes should have correct border radius', () {
      final lightTheme = AppTheme.lightTheme;
      final darkTheme = AppTheme.darkTheme;

      final lightCardShape = lightTheme.cardTheme.shape as RoundedRectangleBorder?;
      final darkCardShape = darkTheme.cardTheme.shape as RoundedRectangleBorder?;

      expect(lightCardShape?.borderRadius, BorderRadius.circular(20));
      expect(darkCardShape?.borderRadius, BorderRadius.circular(20));
    });

    test('Text themes should use correct typography', () {
      final lightTheme = AppTheme.lightTheme;
      final darkTheme = AppTheme.darkTheme;

      // Verify display large
      expect(
        lightTheme.textTheme.displayLarge?.fontSize,
        AppTypography.displayLarge.fontSize,
      );
      expect(
        darkTheme.textTheme.displayLarge?.fontSize,
        AppTypography.displayLarge.fontSize,
      );

      // Verify heading medium
      expect(
        lightTheme.textTheme.headlineMedium?.fontSize,
        AppTypography.headingMedium.fontSize,
      );
      expect(
        darkTheme.textTheme.headlineMedium?.fontSize,
        AppTypography.headingMedium.fontSize,
      );

      // Verify body medium
      expect(
        lightTheme.textTheme.bodyMedium?.fontSize,
        AppTypography.bodyMedium.fontSize,
      );
      expect(
        darkTheme.textTheme.bodyMedium?.fontSize,
        AppTypography.bodyMedium.fontSize,
      );
    });
  });
}
