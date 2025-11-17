import 'package:flutter/material.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_shadows.dart';
import '../../tokens/app_animations.dart';

/// Base card component with consistent styling
/// Provides a foundation for all card variants in the application
class BaseCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final double? borderRadius;
  final bool enableHoverEffect;
  final bool enableTapFeedback;
  final double? elevation;

  const BaseCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.xl),
    this.backgroundColor,
    this.borderColor,
    this.borderRadius = 20,
    this.enableHoverEffect = true,
    this.enableTapFeedback = true,
    this.elevation,
  });

  @override
  State<BaseCard> createState() => _BaseCardState();
}

class _BaseCardState extends State<BaseCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppAnimations.listItemTap,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: AppAnimations.scaleNormal,
      end: AppAnimations.scaleHover,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: AppAnimations.easeOut,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleHoverChange(bool isHovered) {
    if (!widget.enableHoverEffect || _isPressed) return;

    if (isHovered) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  void _handleTapDown(TapDownDetails details) {
    if (!widget.enableTapFeedback || widget.onTap == null) return;
    
    setState(() => _isPressed = true);
    _controller.animateTo(
      0.98,
      duration: AppAnimations.buttonPress,
      curve: AppAnimations.easeOut,
    );
  }

  void _handleTapUp(TapUpDetails details) {
    if (!widget.enableTapFeedback) return;
    
    setState(() => _isPressed = false);
    _controller.animateTo(
      AppAnimations.scaleNormal,
      duration: AppAnimations.fast,
      curve: AppAnimations.easeOut,
    );
  }

  void _handleTapCancel() {
    if (!widget.enableTapFeedback) return;
    
    setState(() => _isPressed = false);
    _controller.animateTo(
      AppAnimations.scaleNormal,
      duration: AppAnimations.fast,
      curve: AppAnimations.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardTheme = theme.cardTheme;

    Widget cardWidget = MouseRegion(
      onEnter: (_) => _handleHoverChange(true),
      onExit: (_) => _handleHoverChange(false),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: GestureDetector(
          onTap: widget.onTap,
          onTapDown: _handleTapDown,
          onTapUp: _handleTapUp,
          onTapCancel: _handleTapCancel,
          child: AnimatedContainer(
            duration: AppAnimations.fast,
            curve: AppAnimations.easeOut,
            decoration: BoxDecoration(
              color: widget.backgroundColor ?? cardTheme.color ?? theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(widget.borderRadius ?? 20),
              border: Border.all(
                color: widget.borderColor ?? theme.colorScheme.outline,
                width: 1,
              ),
              boxShadow: widget.elevation != null
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.08),
                        blurRadius: widget.elevation! * 2,
                        offset: Offset(0, widget.elevation!),
                      ),
                    ]
                  : _isPressed
                      ? AppShadows.getShadowSM(isDark)
                      : AppShadows.getShadowMD(isDark),
            ),
            child: Padding(
              padding: widget.padding!,
              child: widget.child,
            ),
          ),
        ),
      ),
    );

    // Add semantics if card is tappable
    if (widget.onTap != null) {
      cardWidget = Semantics(
        button: true,
        enabled: true,
        child: cardWidget,
      );
    }

    return cardWidget;
  }
}
