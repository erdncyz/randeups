import 'package:flutter/material.dart';
import '../../tokens/app_animations.dart';

/// Wrapper widget that provides smooth fade-in animation for loaded content
class FadeInContent extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Duration delay;
  final Curve curve;

  const FadeInContent({
    super.key,
    required this.child,
    this.duration = AppAnimations.fadeIn,
    this.delay = Duration.zero,
    this.curve = Curves.easeOut,
  });

  @override
  State<FadeInContent> createState() => _FadeInContentState();
}

class _FadeInContentState extends State<FadeInContent>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: widget.curve,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: widget.curve,
    ));

    // Start animation after delay
    Future.delayed(widget.delay, () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacityAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: widget.child,
      ),
    );
  }
}

/// Widget that shows loading skeleton and fades in content when loaded
class LoadingFadeIn extends StatelessWidget {
  final bool isLoading;
  final Widget loadingSkeleton;
  final Widget child;
  final Duration fadeDuration;

  const LoadingFadeIn({
    super.key,
    required this.isLoading,
    required this.loadingSkeleton,
    required this.child,
    this.fadeDuration = AppAnimations.fadeIn,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: fadeDuration,
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: isLoading
          ? loadingSkeleton
          : FadeInContent(
              duration: fadeDuration,
              child: child,
            ),
    );
  }
}

/// Staggered fade-in animation for list items
class StaggeredFadeInList extends StatelessWidget {
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final Duration staggerDelay;
  final Duration itemDuration;
  final ScrollPhysics? physics;
  final EdgeInsetsGeometry? padding;

  const StaggeredFadeInList({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.staggerDelay = const Duration(milliseconds: 50),
    this.itemDuration = AppAnimations.fadeIn,
    this.physics,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: physics,
      padding: padding,
      itemCount: itemCount,
      itemBuilder: (context, index) {
        return FadeInContent(
          duration: itemDuration,
          delay: staggerDelay * index,
          child: itemBuilder(context, index),
        );
      },
    );
  }
}
