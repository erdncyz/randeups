import 'package:flutter/material.dart';

/// Performance optimization utilities for the design system
/// 
/// This file contains helper methods and best practices for optimizing
/// Flutter app performance, including:
/// - Const constructor usage
/// - RepaintBoundary optimization
/// - Image caching strategies
/// - List rendering optimization

class PerformanceUtils {
  PerformanceUtils._();

  /// Wraps a widget with RepaintBoundary for complex widgets
  /// that don't need to repaint when parent rebuilds
  /// 
  /// Use this for:
  /// - Complex card components
  /// - List items with heavy rendering
  /// - Widgets with animations that are independent of parent
  static Widget withRepaintBoundary(Widget child) {
    return RepaintBoundary(child: child);
  }

  /// Creates an optimized list view with proper item extent
  /// for better scrolling performance
  /// 
  /// Use this when all list items have the same height
  static Widget optimizedListView({
    required int itemCount,
    required IndexedWidgetBuilder itemBuilder,
    double? itemExtent,
    EdgeInsetsGeometry? padding,
    ScrollPhysics? physics,
    ScrollController? controller,
  }) {
    return ListView.builder(
      itemCount: itemCount,
      itemBuilder: itemBuilder,
      itemExtent: itemExtent,
      padding: padding,
      physics: physics,
      controller: controller,
      // Add cache extent for better performance
      cacheExtent: 100,
    );
  }

  /// Creates an optimized grid view with proper cache extent
  static Widget optimizedGridView({
    required int itemCount,
    required IndexedWidgetBuilder itemBuilder,
    required SliverGridDelegate gridDelegate,
    EdgeInsetsGeometry? padding,
    ScrollPhysics? physics,
    ScrollController? controller,
  }) {
    return GridView.builder(
      itemCount: itemCount,
      itemBuilder: itemBuilder,
      gridDelegate: gridDelegate,
      padding: padding,
      physics: physics,
      controller: controller,
      // Add cache extent for better performance
      cacheExtent: 100,
    );
  }

  /// Checks if a widget should use const constructor
  /// Returns true if all parameters are compile-time constants
  static bool canBeConst(List<dynamic> parameters) {
    return parameters.every((param) => param is! Function && param is! Widget);
  }
}

/// Extension on BuildContext for performance utilities
extension PerformanceContextExtension on BuildContext {
  /// Returns true if the current device is low-end
  /// Can be used to reduce animations or visual effects
  bool get isLowEndDevice {
    // This is a simplified check - in production, you might want to
    // check actual device specs or use a package like device_info_plus
    return false;
  }

  /// Returns true if the app should use reduced motion
  /// Respects system accessibility settings
  bool get shouldReduceMotion {
    return MediaQuery.of(this).disableAnimations;
  }
}

/// Mixin for StatefulWidgets that need to optimize rebuilds
mixin PerformanceOptimizedState<T extends StatefulWidget> on State<T> {
  /// Override this to prevent unnecessary rebuilds
  @override
  void setState(VoidCallback fn) {
    if (mounted) {
      super.setState(fn);
    }
  }

  /// Debounce helper for expensive operations
  void debounce(VoidCallback action, {Duration delay = const Duration(milliseconds: 300)}) {
    Future.delayed(delay, () {
      if (mounted) {
        action();
      }
    });
  }
}

/// Performance monitoring widget for development
/// Wraps a widget and logs rebuild count
class PerformanceMonitor extends StatefulWidget {
  final Widget child;
  final String name;

  const PerformanceMonitor({
    super.key,
    required this.child,
    required this.name,
  });

  @override
  State<PerformanceMonitor> createState() => _PerformanceMonitorState();
}

class _PerformanceMonitorState extends State<PerformanceMonitor> {
  int _buildCount = 0;

  @override
  Widget build(BuildContext context) {
    _buildCount++;
    // Only log in debug mode
    assert(() {
      debugPrint('${widget.name} rebuilt $_buildCount times');
      return true;
    }());
    return widget.child;
  }
}
