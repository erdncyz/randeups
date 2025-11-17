import 'package:flutter/material.dart';
import '../../tokens/app_colors.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_shadows.dart';

/// Card with shimmer effect for loading states
class ShimmerCard extends StatefulWidget {
  final double? width;
  final double? height;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final Widget? child;

  const ShimmerCard({
    super.key,
    this.width,
    this.height,
    this.borderRadius = 20.0,
    this.padding,
    this.child,
  });

  @override
  State<ShimmerCard> createState() => _ShimmerCardState();
}

class _ShimmerCardState extends State<ShimmerCard>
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

    _animation = Tween<double>(begin: -2.0, end: 2.0).animate(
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? DarkColors.surface : LightColors.surface;
    final highlightColor = isDark
        ? DarkColors.surfaceVariant
        : LightColors.surfaceVariant;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          padding: widget.padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: Border.all(
              color: isDark ? DarkColors.border : LightColors.border,
              width: 1,
            ),
            boxShadow: isDark ? AppShadows.darkShadowMD : AppShadows.lightShadowMD,
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              stops: [
                (_animation.value - 1.0).clamp(0.0, 1.0),
                (_animation.value - 0.5).clamp(0.0, 1.0),
                _animation.value.clamp(0.0, 1.0),
                (_animation.value + 0.5).clamp(0.0, 1.0),
                (_animation.value + 1.0).clamp(0.0, 1.0),
              ],
              colors: [
                baseColor,
                highlightColor,
                highlightColor.withValues(alpha: 0.7),
                highlightColor,
                baseColor,
              ],
            ),
          ),
          child: widget.child,
        );
      },
    );
  }
}

/// Shimmer loading card for user profiles
class ShimmerUserCard extends StatelessWidget {
  const ShimmerUserCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerCard(
      height: 88,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          _ShimmerBox(
            width: 56,
            height: 56,
            borderRadius: 28,
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _ShimmerBox(
                  width: double.infinity,
                  height: 16,
                  borderRadius: 8,
                ),
                const SizedBox(height: AppSpacing.sm),
                _ShimmerBox(
                  width: 120,
                  height: 14,
                  borderRadius: 7,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Shimmer loading card for appointments
class ShimmerAppointmentCard extends StatelessWidget {
  const ShimmerAppointmentCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              _ShimmerBox(
                width: 48,
                height: 48,
                borderRadius: 24,
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ShimmerBox(
                      width: double.infinity,
                      height: 18,
                      borderRadius: 9,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _ShimmerBox(
                      width: 150,
                      height: 14,
                      borderRadius: 7,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _ShimmerBox(
            width: double.infinity,
            height: 14,
            borderRadius: 7,
          ),
          const SizedBox(height: AppSpacing.sm),
          _ShimmerBox(
            width: 200,
            height: 14,
            borderRadius: 7,
          ),
        ],
      ),
    );
  }
}

/// Shimmer loading card for stats
class ShimmerStatsCard extends StatelessWidget {
  const ShimmerStatsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _ShimmerBox(
            width: 80,
            height: 14,
            borderRadius: 7,
          ),
          const SizedBox(height: AppSpacing.md),
          _ShimmerBox(
            width: 120,
            height: 32,
            borderRadius: 16,
          ),
          const SizedBox(height: AppSpacing.sm),
          _ShimmerBox(
            width: 100,
            height: 12,
            borderRadius: 6,
          ),
        ],
      ),
    );
  }
}

/// Internal shimmer box component
class _ShimmerBox extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const _ShimmerBox({
    required this.width,
    required this.height,
    required this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        color: isDark
            ? DarkColors.surfaceVariant.withValues(alpha: 0.3)
            : LightColors.surfaceVariant.withValues(alpha: 0.3),
      ),
    );
  }
}
