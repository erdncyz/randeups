import 'package:flutter/material.dart';
import '../../tokens/app_animations.dart';

/// A wrapper widget that provides tap feedback for list items
/// Adds a subtle scale animation and optional background color change on tap
class ListItemTapFeedback extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final bool enabled;
  final Color? pressedColor;
  final BorderRadius? borderRadius;

  const ListItemTapFeedback({
    super.key,
    required this.child,
    this.onTap,
    this.enabled = true,
    this.pressedColor,
    this.borderRadius,
  });

  @override
  State<ListItemTapFeedback> createState() => _ListItemTapFeedbackState();
}

class _ListItemTapFeedbackState extends State<ListItemTapFeedback>
    with SingleTickerProviderStateMixin {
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
      end: 0.98,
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
    if (!widget.enabled || widget.onTap == null) return;
    
    setState(() => _isPressed = true);
    _controller.forward();
  }

  void _handleTapUp(TapUpDetails details) {
    if (!widget.enabled) return;
    
    setState(() => _isPressed = false);
    _controller.reverse();
  }

  void _handleTapCancel() {
    if (!widget.enabled) return;
    
    setState(() => _isPressed = false);
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectivePressedColor = widget.pressedColor ?? 
        theme.colorScheme.primary.withValues(alpha: 0.05);

    return GestureDetector(
      onTap: widget.enabled ? widget.onTap : null,
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: AnimatedContainer(
          duration: AppAnimations.fast,
          curve: AppAnimations.easeOut,
          decoration: BoxDecoration(
            color: _isPressed ? effectivePressedColor : Colors.transparent,
            borderRadius: widget.borderRadius ?? BorderRadius.circular(12),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
