import 'package:flutter/material.dart';

// Mercato Brand Colors
const kNavyBlue = Color(0xFF0A192F); // Primary Navy Blue
const kGoldAccent = Color(0xFFFFC107); // Gold/Amber accent
const kLightGrey = Color(0xFFF5F6F8); // Light background

// Legacy colors (kept for backward compatibility)
const kGreenThemeColor = Color(0xff2AAB34);
const kPrimaryColor = kNavyBlue; // Now points to Navy Blue
const kAccentColor = kGoldAccent; // Now points to Gold
const kPrimaryTextColor = Color(0xff222222);
const kDividerColor = Color(0xa3000000);
const kBackgroundColor = kLightGrey; // Now points to light grey
const kSuccessColor = Color(0xff4CAF50);

// Design tokens
const double kBorderRadius = 12.0;
const double kCardElevation = 4.0; // Increased for premium feel
const double kLargeBorderRadius = 16.0;
const double kButtonBorderRadius = 12.0;

kNormalTextStyle(
    dynamic font, dynamic color, dynamic fontFamily, dynamic isBold) {
  return TextStyle(
      fontFamily: fontFamily,
      fontSize: font,
      color: color,
      fontWeight: isBold ? FontWeight.bold : null);
}
