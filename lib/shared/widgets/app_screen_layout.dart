import 'package:flutter/material.dart';

import 'package:jamz/core/core.dart';
import 'package:jamz/shared/extensions/context_extensions.dart';

/// Responsive page scaffold used by every form-style screen.
///
/// - Keeps content inside safe areas and centred, capped at
///   [AppSizes.maxContentWidth] on tablets / landscape.
/// - [footer] sticks to the bottom on tall screens; on short screens or when
///   the keyboard is open the whole page scrolls instead of overflowing.
/// - Fades the content in on first build.
class AppScreenLayout extends StatelessWidget {
  const AppScreenLayout({
    super.key,
    required this.children,
    this.footer,
  });

  final List<Widget> children;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: context.hideKeyboard,
        behavior: HitTestBehavior.translucent,
        child: SafeArea(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeIn,
            builder: (context, value, child) =>
                Opacity(opacity: value, child: child),
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
                child: CustomScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    SliverPadding(
                      padding: context.screenPadding,
                      sliver: SliverFillRemaining(
                        hasScrollBody: false,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            context.vGap(24),
                            ...children,
                            if (footer != null) ...[
                              const Spacer(),
                              context.vGap(32),
                              footer!,
                            ],
                            context.vGap(24),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
