import 'package:flutter/material.dart';

import 'package:jamz/core/core.dart';
import 'package:jamz/shared/extensions/context_extensions.dart';

/// Tinted banner with a filled check icon, e.g. "Account created".
class AppSuccessBanner extends StatelessWidget {
  const AppSuccessBanner({
    super.key,
    required this.title,
    this.subtitle,
    this.icon = Icons.check_rounded,
  });

  final String title;
  final String? subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(context.r(16)),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: AppRadius.card,
      ),
      child: Row(
        children: [
          Container(
            width: context.r(40),
            height: context.r(40),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: AppColors.onPrimary,
              size: context.r(AppSizes.icon),
            ),
          ),
          context.hGap(16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.cardTitle),
                if (subtitle != null) ...[
                  context.vGap(2),
                  Text(
                    subtitle!,
                    style: AppTextStyles.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// White card with an icon tile, title, subtitle and a checkbox.
/// Tapping anywhere on the card toggles it.
class AppToggleTile extends StatelessWidget {
  const AppToggleTile({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.card,
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        customBorder: RoundedRectangleBorder(borderRadius: AppRadius.card),
        onTap: () => onChanged(!value),
        child: Padding(
          padding: EdgeInsets.all(context.r(16)),
          child: Row(
            children: [
              Container(
                width: context.r(48),
                height: context.r(48),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: AppRadius.iconButton,
                ),
                child: Icon(
                  icon,
                  color: AppColors.primary,
                  size: context.r(AppSizes.icon),
                ),
              ),
              context.hGap(16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.cardTitle),
                    if (subtitle != null) ...[
                      context.vGap(2),
                      Text(subtitle!, style: AppTextStyles.body),
                    ],
                  ],
                ),
              ),
              context.hGap(8),
              Transform.scale(
                scale: context.scale * 1.2,
                child: Checkbox(
                  value: value,
                  onChanged: (bool? checked) => onChanged(checked ?? false),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
