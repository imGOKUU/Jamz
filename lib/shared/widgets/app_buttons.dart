import 'package:flutter/material.dart';

import 'package:jamz/core/core.dart';
import 'package:jamz/shared/extensions/context_extensions.dart';

/// Filled, full-width primary action (e.g. "Log in", "Create account").
/// Shape and colours come from [AppTheme].
class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: context.r(AppSizes.buttonHeight),
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? SizedBox.square(
                dimension: context.r(22),
                child: const CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.onPrimary,
                ),
              )
            : Text(text),
      ),
    );
  }
}

/// White, outlined, full-width secondary action with an optional icon
/// (e.g. "Continue with Google").
class AppOutlinedButton extends StatelessWidget {
  const AppOutlinedButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
  });

  /// Outlined button preconfigured for Google sign-in.
  const AppOutlinedButton.google({
    super.key,
    required this.text,
    required this.onPressed,
  }) : icon = Icons.g_mobiledata_rounded;

  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: context.r(AppSizes.buttonHeight),
      child: OutlinedButton(
        onPressed: onPressed,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: context.r(30)),
                context.hGap(8),
              ],
              Text(text),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small rounded square back button shown at the top of screens.
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.onPressed});

  /// Defaults to popping the current route.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final double size = context.r(AppSizes.iconButtonSize);
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.iconButton,
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        customBorder:
            RoundedRectangleBorder(borderRadius: AppRadius.iconButton),
        onTap: onPressed ?? () => Navigator.of(context).maybePop(),
        child: SizedBox.square(
          dimension: size,
          child: Icon(
            Icons.chevron_left_rounded,
            color: AppColors.textPrimary,
            size: context.r(26),
          ),
        ),
      ),
    );
  }
}

/// Bold coloured text that acts as a link (e.g. "Forgot password?").
class AppTextLink extends StatelessWidget {
  const AppTextLink({
    super.key,
    required this.text,
    required this.onTap,
    this.style = AppTextStyles.link,
  });

  final String text;
  final VoidCallback? onTap;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Text(text, style: style),
    );
  }
}
