import 'package:flutter/material.dart';

import 'CustomColors.dart';

class AppText {
  AppText._();

  static const String _fontFamily = 'Mulish';

  // Heading Styles
  static const heading1 = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.w700, // Bold
    height: 1.0, // lineHeight: normal (100%)
    color: CustomColors.neutralActive,
  );

  static const heading2 = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w700, // Bold
    height: 1.0, // lineHeight: normal (100%)
    color: CustomColors.neutralActive,
  );

  // Subheading Styles
  static const subheading1 = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600, // SemiBold
    height: 1.67, // lineHeight: 30px / 18px
    color: CustomColors.neutralActive,
  );

  static const subheading2 = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600, // SemiBold
    height: 1.75, // lineHeight: 28px / 16px
    color: CustomColors.neutralActive,
  );

  // Body Text Styles
  static const bodyText1 = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600, // SemiBold
    height: 1.71, // lineHeight: 24px / 14px
    color: CustomColors.neutralActive,
  );

  static const bodyText2 = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400, // Regular
    height: 1.71, // lineHeight: 24px / 14px
    color: CustomColors.neutralActive,
  );

  // Metadata Styles
  static const metadata1 = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400, // Regular
    height: 1.67, // lineHeight: 20px / 12px
    color: CustomColors.neutralActive,
  );

  static const metadata2 = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w400, // Regular
    height: 1.6, // lineHeight: 16px / 10px
    color: CustomColors.neutralActive,
  );

  static const metadata3 = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w600, // SemiBold
    height: 1.6, // lineHeight: 16px / 10px
    color: CustomColors.neutralActive,
  );
}
