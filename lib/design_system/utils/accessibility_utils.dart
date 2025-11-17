import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'dart:math' as math;

/// Utility class for accessibility-related functions and validations
class AccessibilityUtils {
  /// Calculate the contrast ratio between two colors
  /// Returns a value between 1 and 21
  /// WCAG AA requires:
  /// - 4.5:1 for normal text (< 18pt or < 14pt bold)
  /// - 3:1 for large text (>= 18pt or >= 14pt bold)
  static double calculateContrastRatio(Color foreground, Color background) {
    final fgLuminance = _calculateRelativeLuminance(foreground);
    final bgLuminance = _calculateRelativeLuminance(background);
    
    final lighter = math.max(fgLuminance, bgLuminance);
    final darker = math.min(fgLuminance, bgLuminance);
    
    return (lighter + 0.05) / (darker + 0.05);
  }
  
  /// Calculate relative luminance of a color
  /// Based on WCAG 2.0 formula
  static double _calculateRelativeLuminance(Color color) {
    final r = _linearizeColorComponent(color.red / 255.0);
    final g = _linearizeColorComponent(color.green / 255.0);
    final b = _linearizeColorComponent(color.blue / 255.0);
    
    return 0.2126 * r + 0.7152 * g + 0.0722 * b;
  }
  
  /// Linearize a color component value
  static double _linearizeColorComponent(double component) {
    if (component <= 0.03928) {
      return component / 12.92;
    } else {
      return math.pow((component + 0.055) / 1.055, 2.4).toDouble();
    }
  }
  
  /// Check if contrast ratio meets WCAG AA standard for normal text
  static bool meetsWCAGAANormalText(Color foreground, Color background) {
    return calculateContrastRatio(foreground, background) >= 4.5;
  }
  
  /// Check if contrast ratio meets WCAG AA standard for large text
  static bool meetsWCAGAALargeText(Color foreground, Color background) {
    return calculateContrastRatio(foreground, background) >= 3.0;
  }
  
  /// Check if contrast ratio meets WCAG AAA standard for normal text
  static bool meetsWCAGAAANormalText(Color foreground, Color background) {
    return calculateContrastRatio(foreground, background) >= 7.0;
  }
  
  /// Check if contrast ratio meets WCAG AAA standard for large text
  static bool meetsWCAGAAALargeText(Color foreground, Color background) {
    return calculateContrastRatio(foreground, background) >= 4.5;
  }
  
  /// Ensure minimum touch target size (44x44 logical pixels)
  static const double minimumTouchTargetSize = 44.0;
  
  /// Check if a size meets minimum touch target requirements
  static bool meetsTouchTargetSize(double width, double height) {
    return width >= minimumTouchTargetSize && height >= minimumTouchTargetSize;
  }
  
  /// Wrap a widget to ensure minimum touch target size
  static Widget ensureTouchTarget({
    required Widget child,
    double minWidth = minimumTouchTargetSize,
    double minHeight = minimumTouchTargetSize,
  }) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: minWidth,
        minHeight: minHeight,
      ),
      child: child,
    );
  }
  
  /// Create a semantic label for screen readers
  static String createSemanticLabel({
    required String label,
    String? hint,
    String? value,
    bool? isEnabled,
    bool? isSelected,
  }) {
    final parts = <String>[label];
    
    if (value != null && value.isNotEmpty) {
      parts.add(value);
    }
    
    if (hint != null && hint.isNotEmpty) {
      parts.add(hint);
    }
    
    if (isEnabled == false) {
      parts.add('disabled');
    }
    
    if (isSelected == true) {
      parts.add('selected');
    }
    
    return parts.join(', ');
  }
  
  /// Announce a message to screen readers
  static void announceToScreenReader(BuildContext context, String message) {
    // Use SemanticsService to announce
    SemanticsService.announce(message, TextDirection.ltr);
  }
}
