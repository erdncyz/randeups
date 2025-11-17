import 'package:flutter/material.dart';

/// Animation constants and configurations for the application
class AppAnimations {
  // Duration constants
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);
  static const Duration slower = Duration(milliseconds: 800);
  static const Duration slowest = Duration(milliseconds: 1200);

  // Curve constants
  static const Curve easeIn = Curves.easeIn;
  static const Curve easeOut = Curves.easeOut;
  static const Curve easeInOut = Curves.easeInOut;
  static const Curve spring = Curves.elasticOut;

  // Common animation configurations
  static const Duration pageTransition = Duration(milliseconds: 300);
  static const Duration buttonPress = Duration(milliseconds: 100);
  static const Duration fadeIn = Duration(milliseconds: 400);
  static const Duration slideIn = Duration(milliseconds: 350);

  // Specific animation durations
  static const Duration cardHover = Duration(milliseconds: 200);
  static const Duration inputFocus = Duration(milliseconds: 200);
  static const Duration listItemTap = Duration(milliseconds: 150);
  static const Duration shimmer = Duration(milliseconds: 1500);
  
  // Screen animation durations (for consistency across screens)
  static const Duration screenFade = Duration(milliseconds: 800);
  static const Duration screenSlide = Duration(milliseconds: 600);
  static const Duration screenScale = Duration(milliseconds: 1000);
  static const Duration staggerDelay = Duration(milliseconds: 200);

  // Scale values for animations
  static const double scalePressed = 0.95;
  static const double scaleHover = 1.02;
  static const double scaleNormal = 1.0;
}
