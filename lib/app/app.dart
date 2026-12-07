import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jamz/core/core.dart';
import 'package:jamz/shared/shared.dart';

import 'router/app_router.dart';

class JamzApp extends ConsumerWidget {
  const JamzApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Jamz',
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      routerConfig: ref.watch(appRouterProvider),
      // Scales all text with the device width (see ResponsiveContext) while
      // still respecting the user's font size setting, capped so layouts hold.
      builder: (context, child) {
        final MediaQueryData mediaQuery = MediaQuery.of(context);
        final double userScale = mediaQuery.textScaler
            .clamp(maxScaleFactor: AppSizes.maxTextScale)
            .scale(1);
        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: TextScaler.linear(userScale * context.scale),
          ),
          child: child!,
        );
      },
    );
  }
}
