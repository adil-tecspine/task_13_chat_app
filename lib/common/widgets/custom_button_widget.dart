import 'package:base_project_flutter_getx/common/utils/app_text.dart';
import 'package:flutter/material.dart';

import '../utils/CustomColors.dart';
import '../utils/dimens.dart';

enum ButtonType {
  primary,
  secondary,
  ghost,
}

enum ButtonState {
  initial,
  pressed,
  focus,
  disabled,
  loading,
}

/// CustomButtonWidget - A reusable button component based on Figma design system
///
/// Supports three button types (Primary, Secondary, Ghost) with multiple states
/// Font: Mulish SemiBold (600), 16px, line-height 28px
/// Padding: 48px horizontal, 12px vertical
/// Border radius: 30px
class CustomButtonWidget extends StatefulWidget {
  /// Button label text
  final String text;

  /// Callback function when button is tapped
  final VoidCallback? onTap;

  /// Button type (Primary, Secondary, Ghost)
  final ButtonType type;

  /// Whether the button is disabled
  final bool isDisabled;

  /// Whether the button is in loading state
  final bool isLoading;

  /// Custom width (defaults to full width)
  final double? width;

  /// Custom height (defaults to 52px based on padding + text)
  final double? height;

  const CustomButtonWidget({
    super.key,
    required this.text,
    this.onTap,
    this.type = ButtonType.primary,
    this.isDisabled = false,
    this.isLoading = false,
    this.width,
    this.height,
  });

  @override
  State<CustomButtonWidget> createState() => _CustomButtonWidgetState();
}

class _CustomButtonWidgetState extends State<CustomButtonWidget> {
  bool _isPressed = false;
  bool _isFocused = false;

  /// Determine current button state based on conditions
  ButtonState get _currentState {
    if (widget.isLoading) return ButtonState.loading;
    if (widget.isDisabled) return ButtonState.disabled;
    if (_isPressed) return ButtonState.pressed;
    if (_isFocused) return ButtonState.focus;
    return ButtonState.initial;
  }

  /// Get background color based on type and state
  Color _getBackgroundColor() {
    switch (widget.type) {
      case ButtonType.primary:
        switch (_currentState) {
          case ButtonState.initial:
          case ButtonState.focus:
            return CustomColors.brandColorDefault;
          case ButtonState.pressed:
            return CustomColors.brandColorDark;
          case ButtonState.disabled:
          case ButtonState.loading:
            return CustomColors.brandColorDefault.withValues(alpha: 0.4);
        }
      case ButtonType.secondary:
      case ButtonType.ghost:
        return Colors.transparent;
    }
  }

  /// Get text color based on type and state
  Color _getTextColor() {
    switch (widget.type) {
      case ButtonType.primary:
        return CustomColors.neutralOffWhite;
      case ButtonType.secondary:
      case ButtonType.ghost:
        switch (_currentState) {
          case ButtonState.initial:
          case ButtonState.focus:
          case ButtonState.loading:
            return CustomColors.brandColorDefault;
          case ButtonState.pressed:
            return CustomColors.brandColorDark;
          case ButtonState.disabled:
            return CustomColors.brandColorDefault.withValues(alpha: 0.4);
        }
    }
  }

  /// Get border color based on type and state
  Color? _getBorderColor() {
    switch (widget.type) {
      case ButtonType.primary:
      case ButtonType.ghost:
        // Ghost and Primary don't have borders except in focus state
        if (_currentState == ButtonState.focus) {
          return CustomColors.brandColorDefault;
        }
        return null;
      case ButtonType.secondary:
        switch (_currentState) {
          case ButtonState.initial:
            return CustomColors.neutralLine;
          case ButtonState.pressed:
            return CustomColors.brandColorDark;
          case ButtonState.focus:
            return CustomColors.brandColorDefault;
          case ButtonState.disabled:
          case ButtonState.loading:
            return CustomColors.neutralLine;
        }
    }
  }

  /// Get border width
  double _getBorderWidth() {
    if (widget.type == ButtonType.secondary) {
      return Dimens.d1;
    }
    if (_currentState == ButtonState.focus) {
      return Dimens.d2;
    }
    return Dimens.d0;
  }

  void _handleTapDown(TapDownDetails details) {
    if (!widget.isDisabled && !widget.isLoading) {
      setState(() {
        _isPressed = true;
      });
    }
  }

  void _handleTapUp(TapUpDetails details) {
    setState(() {
      _isPressed = false;
    });
  }

  void _handleTapCancel() {
    setState(() {
      _isPressed = false;
    });
  }

  void _handleTap() {
    if (!widget.isDisabled && !widget.isLoading && widget.onTap != null) {
      widget.onTap!();
    }
  }

  @override
  Widget build(BuildContext context) {
    final borderColor = _getBorderColor();
    final borderWidth = _getBorderWidth();

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      onTap: _handleTap,
      child: Focus(
        onFocusChange: (hasFocus) {
          setState(() {
            _isFocused = hasFocus;
          });
        },
        child: Container(
          width: widget.width ?? double.infinity,
          height: widget.height,
          decoration: BoxDecoration(
            color: _getBackgroundColor(),
            borderRadius: BorderRadius.circular(Dimens.d30),
            border: borderColor != null && borderWidth > 0
                ? Border.all(
                    color: borderColor,
                    width: borderWidth,
                  )
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Dimens.d48,
              vertical: Dimens.d12,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Loading indicator
                if (widget.isLoading) ...[
                  SizedBox(
                    width: Dimens.d20,
                    height: Dimens.d20,
                    child: CircularProgressIndicator(
                      strokeWidth: Dimens.d2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _getTextColor(),
                      ),
                    ),
                  ),
                  const SizedBox(width: Dimens.d10),
                ],
                // Button text
                Text(
                  widget.text,
                  style: AppText.subheading2.copyWith(
                    color: _getTextColor(),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
