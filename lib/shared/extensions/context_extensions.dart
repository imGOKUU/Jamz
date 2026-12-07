import 'package:flutter/material.dart';

import 'package:jamz/core/theme/app_shapes.dart';

/// Responsive helpers available on any [BuildContext].
///
/// Usage:
///   height: context.r(56)        // 56 at design width, scaled per device
///   context.vGap(24)             // vertical spacer
///   padding: context.screenPadding
extension ResponsiveContext on BuildContext {
  Size get screenSize => MediaQuery.sizeOf(this);

  /// Scale factor between this device and the design width.
  double get scale {
    final double width =
        screenSize.width.clamp(0.0, AppSizes.maxContentWidth).toDouble();
    return (width / AppSizes.designWidth)
        .clamp(AppSizes.minScale, AppSizes.maxScale)
        .toDouble();
  }

  /// Scales a design value (size, padding, gap) to this device.
  double r(double value) => value * scale;

  SizedBox vGap(double height) => SizedBox(height: r(height));
  SizedBox hGap(double width) => SizedBox(width: r(width));

  EdgeInsets get screenPadding =>
      EdgeInsets.symmetric(horizontal: r(AppSizes.screenPadding));

  void hideKeyboard() => FocusScope.of(this).unfocus();
}
