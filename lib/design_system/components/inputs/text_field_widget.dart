import 'package:flutter/material.dart';
import '../../tokens/app_colors.dart';
import '../../tokens/app_typography.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_animations.dart';

/// A custom text field widget with label, prefix/suffix icons, and various states
class TextFieldWidget extends StatefulWidget {
  final String? label;
  final String? hint;
  final String? errorText;
  final String? successText;
  final TextEditingController? controller;
  final bool obscureText;
  final bool enabled;
  final bool showPasswordToggle;
  final TextInputType? keyboardType;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final int? maxLines;
  final int? minLines;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final bool autofocus;
  final String? Function(String?)? validator;

  const TextFieldWidget({
    super.key,
    this.label,
    this.hint,
    this.errorText,
    this.successText,
    this.controller,
    this.obscureText = false,
    this.enabled = true,
    this.showPasswordToggle = false,
    this.keyboardType,
    this.prefixIcon,
    this.suffixIcon,
    this.onChanged,
    this.onTap,
    this.maxLines = 1,
    this.minLines,
    this.textInputAction,
    this.focusNode,
    this.autofocus = false,
    this.validator,
  });

  @override
  State<TextFieldWidget> createState() => _TextFieldWidgetState();
}

class _TextFieldWidgetState extends State<TextFieldWidget>
    with SingleTickerProviderStateMixin {
  late FocusNode _focusNode;
  late AnimationController _focusController;
  late Animation<double> _scaleAnimation;
  bool _isFocused = false;
  bool _obscureText = false;
  String? _validationError;
  final GlobalKey<FormFieldState> _fieldKey = GlobalKey<FormFieldState>();

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _obscureText = widget.obscureText;
    _focusNode.addListener(_onFocusChange);

    // Listen to controller changes to update validation
    widget.controller?.addListener(_onTextChanged);

    _focusController = AnimationController(
      duration: AppAnimations.inputFocus,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.01,
    ).animate(
      CurvedAnimation(
        parent: _focusController,
        curve: AppAnimations.easeOut,
      ),
    );
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onTextChanged);
    if (widget.focusNode == null) {
      _focusNode.dispose();
    } else {
      _focusNode.removeListener(_onFocusChange);
    }
    _focusController.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    // Update validation error when text changes or form validates
    if (widget.validator != null && widget.controller != null) {
      final error = widget.validator!(widget.controller!.text);
      print('Text changed, validation error: $error'); // Debug
      if (error != _validationError) {
        setState(() {
          _validationError = error;
        });
      }
    }
  }

  void _onFocusChange() {
    setState(() {
      _isFocused = _focusNode.hasFocus;
    });

    if (_isFocused) {
      _focusController.forward();
    } else {
      _focusController.reverse();
    }
  }

  void _togglePasswordVisibility() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = AppColors(isDark: isDark);

    // Determine the current state
    final bool hasError =
        widget.errorText != null && widget.errorText!.isNotEmpty;
    final bool hasSuccess = widget.successText != null &&
        widget.successText!.isNotEmpty &&
        !hasError;

    // Create semantic label for accessibility
    String semanticLabel = widget.label ?? widget.hint ?? 'Text field';
    if (hasError) {
      semanticLabel = '$semanticLabel, error: ${widget.errorText}';
    } else if (hasSuccess) {
      semanticLabel = '$semanticLabel, ${widget.successText}';
    }
    if (!widget.enabled) {
      semanticLabel = '$semanticLabel, disabled';
    }

    // Determine border color based on state
    Color borderColor;
    if (!widget.enabled) {
      borderColor = colors.borderLight;
    } else if (hasError) {
      borderColor = colors.error;
    } else if (hasSuccess) {
      borderColor = colors.success;
    } else if (_isFocused) {
      borderColor = colors.primary;
    } else {
      borderColor = colors.border;
    }

    // Build suffix icon with password toggle if needed
    Widget? suffixWidget;
    if (widget.showPasswordToggle && widget.obscureText) {
      suffixWidget = IconButton(
        icon: Icon(
          _obscureText
              ? Icons.visibility_outlined
              : Icons.visibility_off_outlined,
          color: colors.textTertiary,
          size: 20,
        ),
        onPressed: _togglePasswordVisibility,
        splashRadius: 20,
      );
    } else if (widget.suffixIcon != null) {
      suffixWidget = widget.suffixIcon;
    } else if (hasError) {
      suffixWidget = Icon(
        Icons.error_outline,
        color: colors.error,
        size: 20,
      );
    } else if (hasSuccess) {
      suffixWidget = Icon(
        Icons.check_circle_outline,
        color: colors.success,
        size: 20,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Label
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: AppTypography.labelLarge.copyWith(
              color: hasError
                  ? colors.error
                  : widget.enabled
                      ? colors.textPrimary
                      : colors.textTertiary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],

        // Text Field
        Semantics(
          textField: true,
          enabled: widget.enabled,
          label: semanticLabel,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: AnimatedContainer(
              duration: AppAnimations.inputFocus,
              curve: AppAnimations.easeInOut,
              decoration: BoxDecoration(
                color: widget.enabled ? colors.surface : colors.surfaceVariant,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: borderColor,
                  width: _isFocused ? 2.0 : 1.5,
                ),
              ),
              child: TextFormField(
                key: _fieldKey,
                controller: widget.controller,
                focusNode: _focusNode,
                obscureText: _obscureText,
                enabled: widget.enabled,
                keyboardType: widget.keyboardType,
                onChanged: (value) {
                  widget.onChanged?.call(value);
                  // Trigger validation and update error state
                  if (widget.validator != null) {
                    final error = widget.validator!(value);
                    print('Validation error in onChanged: $error'); // Debug
                    setState(() {
                      _validationError = error;
                    });
                  }
                },
                onTap: widget.onTap,
                maxLines: widget.obscureText ? 1 : widget.maxLines,
                minLines: widget.minLines,
                textInputAction: widget.textInputAction,
                autofocus: widget.autofocus,
                validator: (value) {
                  final error = widget.validator?.call(value);
                  print('Validation error in validator: $error'); // Debug
                  // Update state immediately
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted && error != _validationError) {
                      setState(() {
                        _validationError = error;
                      });
                    }
                  });
                  return error;
                },
                style: AppTypography.bodyLarge.copyWith(
                  color:
                      widget.enabled ? colors.textPrimary : colors.textTertiary,
                ),
                decoration: InputDecoration(
                  hintText: widget.hint,
                  hintStyle: AppTypography.bodyLarge.copyWith(
                    color: colors.textTertiary,
                  ),
                  prefixIcon: widget.prefixIcon != null
                      ? Padding(
                          padding: const EdgeInsets.only(
                            left: AppSpacing.lg,
                            right: AppSpacing.md,
                          ),
                          child: widget.prefixIcon,
                        )
                      : null,
                  prefixIconConstraints: widget.prefixIcon != null
                      ? const BoxConstraints(
                          minWidth: 0,
                          minHeight: 0,
                        )
                      : null,
                  suffixIcon: suffixWidget != null
                      ? Padding(
                          padding: const EdgeInsets.only(
                            left: AppSpacing.md,
                            right: AppSpacing.lg,
                          ),
                          child: suffixWidget,
                        )
                      : null,
                  suffixIconConstraints: suffixWidget != null
                      ? const BoxConstraints(
                          minWidth: 0,
                          minHeight: 0,
                        )
                      : null,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: widget.prefixIcon == null
                        ? AppSpacing.lg
                        : AppSpacing.sm,
                    vertical: AppSpacing.lg,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  errorStyle: const TextStyle(height: 0, fontSize: 0),
                  errorMaxLines: 1,
                ),
                autovalidateMode: AutovalidateMode.disabled,
              ),
            ),
          ),
        ),

        // Validation Error Message
        const SizedBox(height: 6),
        if (_validationError != null && _validationError!.isNotEmpty)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.error_outline,
                size: 14,
                color: colors.error,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _validationError!,
                  style: AppTypography.bodySmall.copyWith(
                    color: colors.error,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          )
        else
          // Placeholder to maintain layout
          const SizedBox(height: 18),

        // Error or Success Message
        if (hasError || hasSuccess) ...[
          const SizedBox(height: AppSpacing.sm),
          AnimatedOpacity(
            duration: AppAnimations.fast,
            opacity: 1.0,
            child: Text(
              hasError ? widget.errorText! : widget.successText!,
              style: AppTypography.bodySmall.copyWith(
                color: hasError ? colors.error : colors.success,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
