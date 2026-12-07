import 'package:flutter/material.dart';

/// Every colour used in the app. Screens and widgets should read colours
/// from here instead of hard-coding hex values.
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFF3E6B53);
  static const Color onPrimary = Colors.white;

  /// Soft tint of [primary] for banners, selected chips and icon tiles.
  static const Color primaryLight = Color(0xFFE3EBE4);

  // Surfaces
  static const Color background = Color(0xFFF3F5F0);
  static const Color surface = Colors.white;

  // Text
  static const Color textPrimary = Color(0xFF16241C);
  static const Color textSecondary = Color(0xFF55635A);
  static const Color textHint = Color(0xFF9AA59E);

  // Lines
  static const Color border = Color(0xFFD6DBD4);
  static const Color divider = Color(0xFFDDE1DA);
  static const Color track = Color(0xFFD3DBD5);

  // Status
  static const Color error = Color(0xFFC0392B);
  static const Color warning = Color(0xFFD08C2C);
  static const Color success = primary;
}
