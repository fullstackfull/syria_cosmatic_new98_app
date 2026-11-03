import 'package:flutter/material.dart';

/// The approved brand palette (Direction B — Dynamic Marketplace).
///
/// Single source for the guideline colours so a widget never re-types a hex.
/// Server-published theme tokens (ThemeStyle) still win inside App Builder
/// sections; these are the app-side fallback and the chrome palette.
class BrandColors {
  BrandColors._();

  static const Color primary = Color(0xFF7B3FE4);
  static const Color blue = Color(0xFF26ABF2);
  static const Color magenta = Color(0xFFBF23CD);
  static const Color ink = Color(0xFF14082E);
  static const Color inkSoft = Color(0xFF2E2350);
  static const Color surface = Color(0xFFF7F5FD);
  static const Color surfaceDeep = Color(0xFFF0EAFC);
  static const Color mutedText = Color(0xFF8B84A3);
  static const Color star = Color(0xFFF5A623);
  static const Color hairline = Color(0x1714082E); // rgba(20,8,46,.09)
}

/// The three approved gradients from the brand guidelines.
class BrandGradients {
  BrandGradients._();

  /// Primary 140°: violet → blue. Headers, primary buttons, «أضف».
  static const LinearGradient primary = LinearGradient(
    begin: Alignment(-0.64, -0.77),
    end: Alignment(0.64, 0.77),
    colors: [BrandColors.primary, BrandColors.blue],
  );

  /// Flash strip: blue → magenta. Flash-deal sections and urgency accents.
  static const LinearGradient flash = LinearGradient(
    begin: AlignmentDirectional.centerStart,
    end: AlignmentDirectional.centerEnd,
    colors: [BrandColors.blue, BrandColors.magenta],
  );

  /// Dark cover 155°: deep violet campaign background.
  static const LinearGradient campaign = LinearGradient(
    begin: Alignment(-0.42, -0.91),
    end: Alignment(0.42, 0.91),
    colors: [Color(0xFF6B2AB8), Color(0xFF4B1B8F), Color(0xFF2C1160)],
    stops: [0.0, 0.45, 0.85],
  );
}
