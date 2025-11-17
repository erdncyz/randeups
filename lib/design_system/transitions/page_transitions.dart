import 'package:flutter/material.dart';
import '../tokens/app_animations.dart';

/// Custom page transition that slides in from right with fade
class SlidePageTransition extends PageRouteBuilder {
  final Widget page;

  SlidePageTransition({
    required this.page,
    RouteSettings? settings,
  }) : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: AppAnimations.pageTransition,
          reverseTransitionDuration: AppAnimations.pageTransition,
          settings: settings ?? const RouteSettings(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            // Slide transition
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;
            final slideTween = Tween(begin: begin, end: end);
            final slideAnimation = animation.drive(
              slideTween.chain(CurveTween(curve: AppAnimations.easeInOut)),
            );

            // Fade transition
            final fadeTween = Tween<double>(begin: 0.0, end: 1.0);
            final fadeAnimation = animation.drive(
              fadeTween.chain(CurveTween(curve: AppAnimations.easeIn)),
            );

            // Secondary animation for the page being replaced
            final secondaryFadeTween = Tween<double>(begin: 1.0, end: 0.95);
            final secondaryFadeAnimation = secondaryAnimation.drive(
              secondaryFadeTween.chain(CurveTween(curve: AppAnimations.easeOut)),
            );

            return FadeTransition(
              opacity: secondaryFadeAnimation,
              child: SlideTransition(
                position: slideAnimation,
                child: FadeTransition(
                  opacity: fadeAnimation,
                  child: child,
                ),
              ),
            );
          },
        );
}

/// Custom page transition that fades in
class FadePageTransition extends PageRouteBuilder {
  final Widget page;

  FadePageTransition({
    required this.page,
    RouteSettings? settings,
  }) : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: AppAnimations.fadeIn,
          reverseTransitionDuration: AppAnimations.fadeIn,
          settings: settings ?? const RouteSettings(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final fadeTween = Tween<double>(begin: 0.0, end: 1.0);
            final fadeAnimation = animation.drive(
              fadeTween.chain(CurveTween(curve: AppAnimations.easeInOut)),
            );

            return FadeTransition(
              opacity: fadeAnimation,
              child: child,
            );
          },
        );
}

/// Custom page transition that scales up with fade
class ScalePageTransition extends PageRouteBuilder {
  final Widget page;

  ScalePageTransition({
    required this.page,
    RouteSettings? settings,
  }) : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: AppAnimations.normal,
          reverseTransitionDuration: AppAnimations.normal,
          settings: settings ?? const RouteSettings(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            // Scale transition
            final scaleTween = Tween<double>(begin: 0.9, end: 1.0);
            final scaleAnimation = animation.drive(
              scaleTween.chain(CurveTween(curve: AppAnimations.easeInOut)),
            );

            // Fade transition
            final fadeTween = Tween<double>(begin: 0.0, end: 1.0);
            final fadeAnimation = animation.drive(
              fadeTween.chain(CurveTween(curve: AppAnimations.easeIn)),
            );

            return FadeTransition(
              opacity: fadeAnimation,
              child: ScaleTransition(
                scale: scaleAnimation,
                child: child,
              ),
            );
          },
        );
}

/// Custom page transitions theme builder using design system constants
class CustomPageTransitionsBuilder extends PageTransitionsBuilder {
  const CustomPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // Slide transition
    const begin = Offset(1.0, 0.0);
    const end = Offset.zero;
    final slideTween = Tween(begin: begin, end: end);
    final slideAnimation = animation.drive(
      slideTween.chain(CurveTween(curve: AppAnimations.easeInOut)),
    );

    // Fade transition
    final fadeTween = Tween<double>(begin: 0.0, end: 1.0);
    final fadeAnimation = animation.drive(
      fadeTween.chain(CurveTween(curve: AppAnimations.easeIn)),
    );

    // Secondary animation for the page being replaced
    final secondaryFadeTween = Tween<double>(begin: 1.0, end: 0.95);
    final secondaryFadeAnimation = secondaryAnimation.drive(
      secondaryFadeTween.chain(CurveTween(curve: AppAnimations.easeOut)),
    );

    return FadeTransition(
      opacity: secondaryFadeAnimation,
      child: SlideTransition(
        position: slideAnimation,
        child: FadeTransition(
          opacity: fadeAnimation,
          child: child,
        ),
      ),
    );
  }
}
