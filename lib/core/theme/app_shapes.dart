import 'package:flutter/material.dart';

/// Corner radii used across the app.
class AppRadius {
  AppRadius._();

  static const double sm = 8;
  static const double md = 14;
  static const double lg = 16;
  static const double xl = 20;
  static const double pill = 100;

  static BorderRadius get field => BorderRadius.circular(md);
  static BorderRadius get button => BorderRadius.circular(lg);
  static BorderRadius get iconButton => BorderRadius.circular(md);
  static BorderRadius get card => BorderRadius.circular(xl);
  static BorderRadius get chip => BorderRadius.circular(pill);
}

/// Fixed sizes (before responsive scaling) and layout limits.
class AppSizes {
  AppSizes._();

  /// Phone width the designs are drawn at; everything scales from this.
  static const double designWidth = 375;

  /// Content stops growing past this width (tablets, landscape).
  static const double maxContentWidth = 480;

  /// Responsive scale is clamped to this range.
  static const double minScale = 0.85;
  static const double maxScale = 1.2;

  /// Upper limit for the user's system font size setting.
  static const double maxTextScale = 1.3;

  static const double screenPadding = 24;
  static const double buttonHeight = 56;
  static const double iconButtonSize = 44;
  static const double icon = 22;
}
