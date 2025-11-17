import 'package:flutter/material.dart';

/// Shadow definitions for the application
class AppShadows {
  // Light mode shadows
  static List<BoxShadow> lightShadowSM = [
    BoxShadow(
      color: Colors.black.withOpacity(0.05),
      blurRadius: 4,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> lightShadowMD = [
    BoxShadow(
      color: Colors.black.withOpacity(0.08),
      blurRadius: 8,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> lightShadowLG = [
    BoxShadow(
      color: Colors.black.withOpacity(0.1),
      blurRadius: 16,
      offset: const Offset(0, 8),
    ),
  ];

  // Dark mode shadows
  static List<BoxShadow> darkShadowSM = [
    BoxShadow(
      color: Colors.black.withOpacity(0.2),
      blurRadius: 4,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> darkShadowMD = [
    BoxShadow(
      color: Colors.black.withOpacity(0.3),
      blurRadius: 8,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> darkShadowLG = [
    BoxShadow(
      color: Colors.black.withOpacity(0.4),
      blurRadius: 16,
      offset: const Offset(0, 8),
    ),
  ];

  /// Get shadows based on theme mode
  static List<BoxShadow> getShadowSM(bool isDark) {
    return isDark ? darkShadowSM : lightShadowSM;
  }

  static List<BoxShadow> getShadowMD(bool isDark) {
    return isDark ? darkShadowMD : lightShadowMD;
  }

  static List<BoxShadow> getShadowLG(bool isDark) {
    return isDark ? darkShadowLG : lightShadowLG;
  }
}
