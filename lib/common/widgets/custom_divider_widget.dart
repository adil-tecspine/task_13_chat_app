import 'package:flutter/material.dart';

import '../utils/CustomColors.dart';
import '../utils/dimens.dart';

/*
This File is Created on 2025-10-23
All rights are reserved for this project.
 */

/// CustomDividerWidget - A reusable divider component based on Figma design system
///
/// Supports two variants:
/// 1. Line only - Simple horizontal line divider
/// 2. Text divider - Divider with text in the middle (e.g., date, "OR", etc.)
///
/// Default color: #EDEDED (Neutral/Line)
/// Default thickness: 1px
class CustomDividerWidget extends StatelessWidget {
  /// Optional text to display in the middle of the divider
  /// If null, shows line-only divider
  final String? text;

  /// Color of the divider line
  final Color? color;

  /// Thickness of the divider line
  final double? thickness;

  /// Spacing between the text and divider lines (only applies when text is not null)
  final double? spacing;

  /// Text color (only applies when text is not null)
  final Color? textColor;

  /// Text font size (only applies when text is not null)
  final double? textFontSize;

  /// Text font weight (only applies when text is not null)
  final FontWeight? textFontWeight;

  /// Horizontal margin/indent from the edges
  final double? indent;

  /// Horizontal margin/indent from the end edge
  final double? endIndent;

  const CustomDividerWidget({
    super.key,
    this.text,
    this.color,
    this.thickness,
    this.spacing,
    this.textColor,
    this.textFontSize,
    this.textFontWeight,
    this.indent,
    this.endIndent,
  });

  /// Factory constructor for line-only divider
  const CustomDividerWidget.lineOnly({
    Key? key,
    Color? color,
    double? thickness,
    double? indent,
    double? endIndent,
  }) : this(
          key: key,
          text: null,
          color: color,
          thickness: thickness,
          indent: indent,
          endIndent: endIndent,
        );

  /// Factory constructor for text divider
  const CustomDividerWidget.withText({
    Key? key,
    required String text,
    Color? color,
    double? thickness,
    double? spacing,
    Color? textColor,
    double? textFontSize,
    FontWeight? textFontWeight,
    double? indent,
    double? endIndent,
  }) : this(
          key: key,
          text: text,
          color: color,
          thickness: thickness,
          spacing: spacing,
          textColor: textColor,
          textFontSize: textFontSize,
          textFontWeight: textFontWeight,
          indent: indent,
          endIndent: endIndent,
        );

  @override
  Widget build(BuildContext context) {
    // If no text, show simple line divider
    if (text == null || text!.isEmpty) {
      return _buildLineOnlyDivider();
    }

    // Show text divider with lines on both sides
    return _buildTextDivider();
  }

  /// Build simple horizontal line divider
  Widget _buildLineOnlyDivider() {
    return Container(
      margin: EdgeInsets.only(
        left: indent ?? Dimens.d0,
        right: endIndent ?? Dimens.d0,
      ),
      height: thickness ?? Dimens.d1,
      decoration: BoxDecoration(
        color: color ?? CustomColors.neutralLine,
      ),
    );
  }

  /// Build divider with text in the middle
  Widget _buildTextDivider() {
    return Container(
      margin: EdgeInsets.only(
        left: indent ?? Dimens.d0,
        right: endIndent ?? Dimens.d0,
      ),
      child: Row(
        children: [
          // Left divider line
          Expanded(
            child: Container(
              height: thickness ?? Dimens.d1,
              decoration: BoxDecoration(
                color: color ?? CustomColors.neutralLine,
              ),
            ),
          ),

          // Spacing
          SizedBox(width: spacing ?? Dimens.d16),

          // Text in the middle
          Text(
            text!,
            style: TextStyle(
              fontFamily: 'Mulish',
              fontSize: textFontSize ?? Dimens.d12,
              fontWeight: textFontWeight ?? FontWeight.w400, // Regular
              height: 20 / (textFontSize ?? Dimens.d12), // line-height 20px
              color: textColor ?? CustomColors.neutralDisabled,
            ),
          ),

          // Spacing
          SizedBox(width: spacing ?? Dimens.d16),

          // Right divider line
          Expanded(
            child: Container(
              height: thickness ?? Dimens.d1,
              decoration: BoxDecoration(
                color: color ?? CustomColors.neutralLine,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
