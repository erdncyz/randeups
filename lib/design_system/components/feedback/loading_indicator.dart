import 'package:flutter/material.dart';
import '../../tokens/app_colors.dart';
import '../../tokens/app_spacing.dart';

/// Loading indicator component with spinner and skeleton variants
class LoadingIndicator extends StatelessWidget {
  final LoadingVariant variant;
  final double? size;
  final String? message;

  const LoadingIndicator({
    super.key,
    this.variant = LoadingVariant.spinner,
    this.size,
    this.message,
  });

  const LoadingIndicator.spinner({
    super.key,
    this.size,
    this.message,
  }) : variant = LoadingVariant.spinner;

  const LoadingIndicator.skeleton({
    super.key,
    this.size,
    this.message,
  }) : variant = LoadingVariant.skeleton;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (variant == LoadingVariant.spinner)
            _buildSpinner(isDark)
          else
            _buildSkeleton(isDark),
          if (message != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(
              message!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isDark ? DarkColors.textSecondary : LightColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSpinner(bool isDark) {
    return SizedBox(
      width: size ?? 40,
      height: size ?? 40,
      child: CircularProgressIndicator(
        strokeWidth: 3,
        valueColor: AlwaysStoppedAnimation<Color>(
          isDark ? DarkColors.primary : LightColors.primary,
        ),
      ),
    );
  }

  Widget _buildSkeleton(bool isDark) {
    return _SkeletonLoader(
      width: size ?? 200,
      height: size ?? 20,
      isDark: isDark,
    );
  }
}

/// Skeleton loader for content placeholders
class SkeletonLoader extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const SkeletonLoader({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 8.0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return _SkeletonLoader(
      width: width,
      height: height,
      borderRadius: borderRadius,
      isDark: isDark,
    );
  }
}

class _SkeletonLoader extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;
  final bool isDark;

  const _SkeletonLoader({
    required this.width,
    required this.height,
    this.borderRadius = 8.0,
    required this.isDark,
  });

  @override
  State<_SkeletonLoader> createState() => _SkeletonLoaderState();
}

class _SkeletonLoaderState extends State<_SkeletonLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
    
    _animation = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              stops: [
                _animation.value - 0.3,
                _animation.value,
                _animation.value + 0.3,
              ].map((stop) => stop.clamp(0.0, 1.0)).toList(),
              colors: widget.isDark
                  ? [
                      DarkColors.surfaceVariant,
                      DarkColors.surfaceVariant.withValues(alpha: 0.5),
                      DarkColors.surfaceVariant,
                    ]
                  : [
                      LightColors.surfaceVariant,
                      LightColors.surfaceVariant.withValues(alpha: 0.5),
                      LightColors.surfaceVariant,
                    ],
            ),
          ),
        );
      },
    );
  }
}

enum LoadingVariant {
  spinner,
  skeleton,
}
