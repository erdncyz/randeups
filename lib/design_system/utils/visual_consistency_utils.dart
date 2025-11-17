import 'package:flutter/material.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_animations.dart';
import '../tokens/app_shadows.dart';

/// Utilities for maintaining visual consistency across the application
class VisualConsistencyUtils {
  /// Standard border radius for different component types
  static BorderRadius get buttonRadius => BorderRadius.circular(AppSpacing.radiusMD);
  static BorderRadius get cardRadius => BorderRadius.circular(AppSpacing.radiusLG);
  static BorderRadius get inputRadius => BorderRadius.circular(AppSpacing.radiusMD);
  static BorderRadius get dialogRadius => BorderRadius.circular(AppSpacing.radiusLG);
  static BorderRadius get chipRadius => BorderRadius.circular(AppSpacing.radiusLG);
  static BorderRadius get snackBarRadius => BorderRadius.circular(AppSpacing.radiusSM);
  static BorderRadius get avatarRadius => BorderRadius.circular(AppSpacing.radiusRound);
  
  /// Standard animation durations for different interactions
  static Duration get buttonAnimation => AppAnimations.buttonPress;
  static Duration get cardAnimation => AppAnimations.cardHover;
  static Duration get pageAnimation => AppAnimations.pageTransition;
  static Duration get fadeAnimation => AppAnimations.screenFade;
  static Duration get slideAnimation => AppAnimations.screenSlide;
  
  /// Standard shadows for different component types
  static List<BoxShadow> cardShadow(bool isDark) => AppShadows.getShadowMD(isDark);
  static List<BoxShadow> buttonShadow(bool isDark) => AppShadows.getShadowSM(isDark);
  static List<BoxShadow> dialogShadow(bool isDark) => AppShadows.getShadowLG(isDark);
  
  /// Standard spacing for different layout contexts
  static EdgeInsets get screenPadding => AppSpacing.screenPadding;
  static EdgeInsets get cardPadding => AppSpacing.paddingLG;
  static EdgeInsets get buttonPadding => AppSpacing.paddingLG;
  static EdgeInsets get listItemPadding => AppSpacing.paddingMD;
  
  /// Standard sizes for interactive elements (accessibility)
  static const double minTouchTarget = 44.0;
  static const double iconButtonSize = 48.0;
  static const double buttonHeight = 56.0;
  static const double inputHeight = 56.0;
  
  /// Validate that a widget meets minimum touch target size
  static bool meetsMinimumTouchTarget(Size size) {
    return size.width >= minTouchTarget && size.height >= minTouchTarget;
  }
  
  /// Get consistent elevation for different component types
  static double getElevation(String componentType) {
    switch (componentType) {
      case 'card':
        return 2.0;
      case 'button':
        return 1.0;
      case 'dialog':
        return 8.0;
      case 'appBar':
        return 0.0; // Using border instead
      case 'bottomNav':
        return 0.0; // Using border instead
      default:
        return 0.0;
    }
  }
}
