import 'package:flutter/material.dart';

import '../utils/CustomColors.dart';
import '../utils/app_text.dart';
import '../utils/dimens.dart';

/*
This File is Created by Faizan Saeed on 5/1/2025
All rights are reserved for this project.
 */

class CustomInputWidget extends StatefulWidget {
  final TextEditingController? controller;
  final String? hintText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool enabled;
  final bool obscureText;
  final TextInputType? keyboardType;
  final int? maxLines;
  final int? minLines;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final VoidCallback? onSuffixIconTap;
  final VoidCallback? onPrefixIconTap;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final bool readOnly;
  final VoidCallback? onTap;

  const CustomInputWidget({
    super.key,
    this.controller,
    this.hintText = 'Placeholder',
    this.prefixIcon,
    this.suffixIcon,
    this.enabled = true,
    this.obscureText = false,
    this.keyboardType,
    this.maxLines = 1,
    this.minLines,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.onSuffixIconTap,
    this.onPrefixIconTap,
    this.focusNode,
    this.textInputAction,
    this.readOnly = false,
    this.onTap,
  });

  @override
  State<CustomInputWidget> createState() => _CustomInputWidgetState();
}

class _CustomInputWidgetState extends State<CustomInputWidget> {
  late FocusNode _focusNode;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    if (widget.focusNode == null) {
      _focusNode.dispose();
    } else {
      _focusNode.removeListener(_onFocusChange);
    }
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {
      _isFocused = _focusNode.hasFocus;
    });
  }

  Color _getBorderColor() {
    if (!widget.enabled) {
      return CustomColors.neutralDisabled;
    }
    if (_isFocused) {
      return CustomColors.neutralLine;
    }
    return CustomColors.neutralOffWhite;
  }

  Color _getBackgroundColor() {
    if (!widget.enabled) {
      return CustomColors.neutralDisabled;
    }
    return CustomColors.neutralOffWhite;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _getBackgroundColor(),
        borderRadius: BorderRadius.circular(Dimens.d4),
        border: Border.all(
          color: _getBorderColor(),
          width: Dimens.d2,
        ),
      ),
      child: Row(
        children: [
          // Prefix Icon
          if (widget.prefixIcon != null) ...[
            const SizedBox(width: Dimens.d8),
            GestureDetector(
              onTap: widget.onPrefixIconTap,
              child: SizedBox(
                width: Dimens.d24,
                height: Dimens.d24,
                child: widget.prefixIcon,
              ),
            ),
            const SizedBox(width: Dimens.d8),
          ] else
            const SizedBox(width: Dimens.d8),

          // Text Field
          Expanded(
            child: TextFormField(
              controller: widget.controller,
              focusNode: _focusNode,
              enabled: widget.enabled,
              obscureText: widget.obscureText,
              keyboardType: widget.keyboardType,
              maxLines: widget.maxLines,
              minLines: widget.minLines,
              validator: widget.validator,
              onChanged: widget.onChanged,
              onFieldSubmitted: widget.onSubmitted,
              textInputAction: widget.textInputAction,
              readOnly: widget.readOnly,
              onTap: widget.onTap,
              style: AppText.bodyText1.copyWith(
                color: widget.enabled
                    ? CustomColors.neutralActive
                    : CustomColors.neutralDisabled,
              ),
              decoration: InputDecoration(
                hintText: widget.hintText,
                hintStyle: AppText.bodyText1.copyWith(
                  color: CustomColors.neutralDisabled,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: Dimens.d6,
                  horizontal: Dimens.d0,
                ),
                isDense: true,
              ),
            ),
          ),

          // Suffix Icon
          if (widget.suffixIcon != null) ...[
            const SizedBox(width: Dimens.d8),
            GestureDetector(
              onTap: widget.onSuffixIconTap,
              child: SizedBox(
                width: Dimens.d24,
                height: Dimens.d24,
                child: widget.suffixIcon,
              ),
            ),
            const SizedBox(width: Dimens.d8),
          ] else
            const SizedBox(width: Dimens.d8),
        ],
      ),
    );
  }
}
