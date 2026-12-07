import 'package:flutter/material.dart';

import 'package:jamz/core/core.dart';
import 'package:jamz/shared/extensions/context_extensions.dart';
import 'app_buttons.dart';

/// Screen title with an optional subtitle underneath.
class AppHeader extends StatelessWidget {
  const AppHeader({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.heading),
        if (subtitle != null) ...[
          context.vGap(10),
          Text(subtitle!, style: AppTextStyles.subtitle),
        ],
      ],
    );
  }
}

/// Horizontal line with centred text, e.g. "or" / "or with email".
class AppTextDivider extends StatelessWidget {
  const AppTextDivider({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.r(16)),
          child: Text(
            text,
            style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w500),
          ),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}

/// "Question? Action" line, e.g. "New to Jamz? Create account".
class AppFooterPrompt extends StatelessWidget {
  const AppFooterPrompt({
    super.key,
    required this.text,
    required this.actionText,
    required this.onTap,
  });

  final String text;
  final String actionText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('$text ', style: AppTextStyles.body),
        AppTextLink(
          text: actionText,
          onTap: onTap,
          style: AppTextStyles.link.copyWith(
            fontSize: AppTextStyles.body.fontSize,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

/// Row of rounded bars, the first [filled] of which are coloured.
/// Used by [AppStepIndicator] and password strength meters.
class AppSegmentedBar extends StatelessWidget {
  const AppSegmentedBar({
    super.key,
    required this.total,
    required this.filled,
    this.color = AppColors.primary,
    this.height = 4,
    this.gap = 6,
    this.segmentWidth,
  });

  final int total;
  final int filled;
  final Color color;
  final double height;
  final double gap;

  /// Fixed width per segment; when null the segments share the full width.
  final double? segmentWidth;

  @override
  Widget build(BuildContext context) {
    final List<Widget> segments = [];
    for (int i = 0; i < total; i++) {
      if (i > 0) segments.add(context.hGap(gap));
      final Widget bar = AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: segmentWidth == null ? null : context.r(segmentWidth!),
        height: context.r(height),
        decoration: BoxDecoration(
          color: i < filled ? color : AppColors.track,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
      );
      segments.add(segmentWidth == null ? Expanded(child: bar) : bar);
    }
    return Row(
      mainAxisSize: segmentWidth == null ? MainAxisSize.max : MainAxisSize.min,
      children: segments,
    );
  }
}

/// "Step 1 of 2  ▬ ▬" progress indicator.
///
/// With [spread] the label and bars sit at opposite ends of the row.
class AppStepIndicator extends StatelessWidget {
  const AppStepIndicator({
    super.key,
    required this.current,
    required this.total,
    this.spread = false,
  });

  final int current;
  final int total;
  final bool spread;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: spread ? MainAxisSize.max : MainAxisSize.min,
      children: [
        Text(
          'Step $current of $total',
          style: AppTextStyles.caption.copyWith(fontSize: 14),
        ),
        spread ? const Spacer() : context.hGap(12),
        AppSegmentedBar(
          total: total,
          filled: current,
          height: 6,
          gap: 4,
          segmentWidth: 18,
        ),
      ],
    );
  }
}
