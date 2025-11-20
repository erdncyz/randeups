import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../components/feedback/loading_indicator.dart';
import '../components/feedback/error_state.dart';

/// Screen wrapper pattern that provides consistent screen structure
/// with safe area handling, background gradient, scroll behavior,
/// loading states, error states, and pull-to-refresh support.
///
/// This wrapper ensures all screens follow the same design patterns
/// and provides a unified user experience across the application.
class ScreenWrapper extends StatelessWidget {
  /// The main content of the screen
  final Widget child;

  /// Whether to wrap the content in a scrollable view
  final bool scrollable;

  /// Whether to apply screen padding to the content
  final bool applyPadding;

  /// Custom padding (overrides default screen padding if provided)
  final EdgeInsets? padding;

  /// Whether to show a background gradient
  final bool showGradient;

  /// Loading state - when true, shows loading indicator instead of content
  final bool isLoading;

  /// Loading message to display
  final String? loadingMessage;

  /// Error state - when true, shows error state instead of content
  final bool hasError;

  /// Error message to display
  final String? errorMessage;

  /// Error title to display
  final String? errorTitle;

  /// Callback for retry action in error state
  final VoidCallback? onRetry;

  /// Pull-to-refresh callback
  final Future<void> Function()? onRefresh;

  /// Whether to apply safe area insets
  final bool useSafeArea;

  /// Custom background color (overrides gradient if provided)
  final Color? backgroundColor;

  /// Scroll physics for scrollable content
  final ScrollPhysics? physics;

  /// Scroll controller for scrollable content
  final ScrollController? scrollController;

  const ScreenWrapper({
    super.key,
    required this.child,
    this.scrollable = true,
    this.applyPadding = true,
    this.padding,
    this.showGradient = true,
    this.isLoading = false,
    this.loadingMessage,
    this.hasError = false,
    this.errorMessage,
    this.errorTitle,
    this.onRetry,
    this.onRefresh,
    this.useSafeArea = true,
    this.backgroundColor,
    this.physics,
    this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Widget content = _buildContent(context, isDark);

    // Apply safe area if needed
    if (useSafeArea) {
      content = SafeArea(child: content);
    }

    // Apply background
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: _buildBackgroundDecoration(isDark),
      child: content,
    );
  }

  Widget _buildContent(BuildContext context, bool isDark) {
    // Show loading state
    if (isLoading) {
      return LoadingIndicator.spinner(
        message: loadingMessage,
      );
    }

    // Show error state
    if (hasError) {
      return ErrorState(
        title: errorTitle ?? 'Something went wrong',
        message:
            errorMessage ?? 'An unexpected error occurred. Please try again.',
        onRetry: onRetry,
      );
    }

    // Build main content
    Widget mainContent = child;

    // Apply padding if needed
    if (applyPadding) {
      mainContent = Padding(
        padding: padding ?? AppSpacing.screenPadding,
        child: mainContent,
      );
    }

    // Make scrollable if needed
    if (scrollable) {
      mainContent = SingleChildScrollView(
        physics: physics ?? const AlwaysScrollableScrollPhysics(),
        controller: scrollController,
        child: mainContent,
      );
    }

    // Add pull-to-refresh if callback provided
    if (onRefresh != null) {
      mainContent = RefreshIndicator(
        onRefresh: onRefresh!,
        color: isDark ? DarkColors.primary : LightColors.primary,
        backgroundColor: isDark ? DarkColors.surface : LightColors.surface,
        child: mainContent,
      );
    }

    return mainContent;
  }

  BoxDecoration _buildBackgroundDecoration(bool isDark) {
    // Use custom background color if provided
    if (backgroundColor != null) {
      return BoxDecoration(color: backgroundColor);
    }

    // Use gradient if enabled
    if (showGradient) {
      return BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  DarkColors.background,
                  DarkColors.background,
                  DarkColors.surface.withValues(alpha: 0.3),
                ]
              : [
                  LightColors.background,
                  LightColors.background,
                  LightColors.primary.withValues(alpha: 0.02),
                ],
        ),
      );
    }

    // Use solid background color
    return BoxDecoration(
      color: isDark ? DarkColors.background : LightColors.background,
    );
  }
}

/// Screen wrapper variant for list-based screens
/// Provides optimized scrolling for lists with pull-to-refresh
class ListScreenWrapper extends StatelessWidget {
  /// The list view widget
  final Widget child;

  /// Whether to apply screen padding to the list
  final bool applyPadding;

  /// Custom padding (overrides default screen padding if provided)
  final EdgeInsets? padding;

  /// Whether to show a background gradient
  final bool showGradient;

  /// Loading state - when true, shows loading indicator instead of content
  final bool isLoading;

  /// Loading message to display
  final String? loadingMessage;

  /// Error state - when true, shows error state instead of content
  final bool hasError;

  /// Error message to display
  final String? errorMessage;

  /// Error title to display
  final String? errorTitle;

  /// Callback for retry action in error state
  final VoidCallback? onRetry;

  /// Pull-to-refresh callback
  final Future<void> Function()? onRefresh;

  /// Whether to apply safe area insets
  final bool useSafeArea;

  /// Custom background color (overrides gradient if provided)
  final Color? backgroundColor;

  const ListScreenWrapper({
    super.key,
    required this.child,
    this.applyPadding = false,
    this.padding,
    this.showGradient = true,
    this.isLoading = false,
    this.loadingMessage,
    this.hasError = false,
    this.errorMessage,
    this.errorTitle,
    this.onRetry,
    this.onRefresh,
    this.useSafeArea = true,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Widget content = _buildContent(context, isDark);

    // Apply safe area if needed
    if (useSafeArea) {
      content = SafeArea(child: content);
    }

    // Apply background
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: _buildBackgroundDecoration(isDark),
      child: content,
    );
  }

  Widget _buildContent(BuildContext context, bool isDark) {
    // Show loading state
    if (isLoading) {
      return LoadingIndicator.spinner(
        message: loadingMessage,
      );
    }

    // Show error state
    if (hasError) {
      return ErrorState(
        title: errorTitle ?? 'Something went wrong',
        message:
            errorMessage ?? 'An unexpected error occurred. Please try again.',
        onRetry: onRetry,
      );
    }

    // Build main content
    Widget mainContent = child;

    // Apply padding if needed
    if (applyPadding) {
      mainContent = Padding(
        padding: padding ?? AppSpacing.screenPadding,
        child: mainContent,
      );
    }

    // Add pull-to-refresh if callback provided
    if (onRefresh != null) {
      mainContent = RefreshIndicator(
        onRefresh: onRefresh!,
        color: isDark ? DarkColors.primary : LightColors.primary,
        backgroundColor: isDark ? DarkColors.surface : LightColors.surface,
        child: mainContent,
      );
    }

    return mainContent;
  }

  BoxDecoration _buildBackgroundDecoration(bool isDark) {
    // Use custom background color if provided
    if (backgroundColor != null) {
      return BoxDecoration(color: backgroundColor);
    }

    // Use gradient if enabled
    if (showGradient) {
      return BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  DarkColors.background,
                  DarkColors.background,
                  DarkColors.surface.withValues(alpha: 0.3),
                ]
              : [
                  LightColors.background,
                  LightColors.background,
                  LightColors.primary.withValues(alpha: 0.02),
                ],
        ),
      );
    }

    // Use solid background color
    return BoxDecoration(
      color: isDark ? DarkColors.background : LightColors.background,
    );
  }
}
