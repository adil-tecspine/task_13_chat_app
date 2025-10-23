import 'package:flutter/material.dart';

/*
This File is Created by Faizan Saeed on 5/1/2025
All rights are reserved for this project.
 */
class CustomColors {
  CustomColors._();

  // Brand Colors
  static const brandColorDark = Color(0xFF001A83);
  static const brandColorDefault = Color(0xFF002DE3);
  static const brandColorDarkMode = Color(0xFF375FFF);
  static const brandColorLight = Color(0xFF879FFF);
  static const brandColorBackground = Color(0xFFD2D5F9);

  // Neutral Colors
  static const neutralActive = Color(0xFF0F1828);
  static const neutralDark = Color(0xFF152033);
  static const neutralBody = Color(0xFF1B2B48);
  static const neutralWeak = Color(0xFFA4A4A4);
  static const neutralDisabled = Color(0xFFADB5BD);
  static const neutralLine = Color(0xFFEDEDED);
  static const neutralOffWhite = Color(0xFFF7F7FC);
  static const neutralWhite = Color(0xFFFFFFFF);

  // Accent Colors
  static const accentDanger = Color(0xFFE94242);
  static const accentWarning = Color(0xFFFDCF41);
  static const accentSuccess = Color(0xFF2CC069);
  static const accentSafe = Color(0xFF7BCBCF);

  // Gradients
  static const gradientStyle01 = LinearGradient(
    colors: [Color(0xFF002DE3), Color(0xFF375FFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const gradientStyle02 = LinearGradient(
    colors: [Color(0xFFE94242), Color(0xFFFDCF41)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
