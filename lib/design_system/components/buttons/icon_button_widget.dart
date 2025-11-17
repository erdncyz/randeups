import 'package:flutter/material.dart';
import '../../tokens/app_colors.dart';
import '../../tokens/app_animations.dart';

/// Icon-only button with press animation and visual feedback
/// Ensures minimum 44x44 touch target for accessibility
class IconButtonWidget extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final bool isDisabled;
  final Color? iconColor;
  final Color? backgroundColor;
  final double size;
  final double iconSize;
  final String? tooltip;

  const IconButtonWidget({
    super.key,
    required this.icon,
    this.onPressed,
    this.isDisabled = false,
    this.iconColor,
    this.backgroundColor,
    this.size = 44,
    this.iconSize = 24,
    this.tooltip,
  });

  @override
  State<IconButtonWidget> createState() => _IconButtonWidgetState();
}

class _IconButtonWidgetState extends State<IconButtonWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppAnimations.buttonPress,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: AppAnimations.scaleNormal,
      end: AppAnimations.scalePressed,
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

  void _handleTapDown(TapDownDetails details) {
    if (!widget.isDisabled) {
      setState(() => _isPressed = true);
      _controller.forward();
    }
  }

  void _handleTapUp(TapUpDetails details) {
    if (!widget.isDisabled) {
      setState(() => _isPressed = false);
      _controller.reverse();
    }
  }

  void _handleTapCancel() {
    if (!widget.isDisabled) {
      setState(() => _isPressed = false);
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colors = AppColors(isDark: isDark);
    
    final effectiveIconColor = widget.iconColor ?? colors.textPrimary;
    final effectiveBackgroundColor = widget.backgroundColor ?? Colors.transparent;
    
    // Create semantic label for accessibility
    String semanticLabel = widget.tooltip ?? 'Button';
    if (widget.isDisabled) {
      semanticLabel = '$semanticLabel, disabled';
    }
    
    Widget button = Semantics(
      button: true,
      enabled: !widget.isDisabled,
      label: semanticLabel,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: GestureDetector(
          onTapDown: _handleTapDown,
          onTapUp: _handleTapUp,
          onTapCancel: _handleTapCancel,
          onTap: widget.isDisabled ? null : widget.onPressed,
          child: Opacity(
            opacity: widget.isDisabled ? 0.5 : 1.0,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                color: effectiveBackgroundColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: widget.isDisabled ? null : widget.onPressed,
                  borderRadius: BorderRadius.circular(12),
                  child: Center(
                    child: Icon(
                      widget.icon,
                      color: effectiveIconColor,
                      size: widget.iconSize,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    
    // Wrap with tooltip if provided
    if (widget.tooltip != null) {
      button = Tooltip(
        message: widget.tooltip!,
        child: button,
      );
    }
    
    return button;
  }
}
