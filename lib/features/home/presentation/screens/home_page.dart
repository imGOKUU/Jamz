import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jamz/app/router/app_router.dart';
import 'package:jamz/features/auth/domain/entities/app_user.dart';
import 'package:jamz/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:jamz/shared/shared.dart';

/// Placeholder home screen: shows the signed-in user and lets them log out.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    await ref.read(authSessionProvider.notifier).logout();
    if (context.mounted) context.go(AppRoutes.welcome);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppUser? user = ref.watch(authSessionProvider).value;

    return AppScreenLayout(
      footer: AppOutlinedButton(
        text: 'Log out',
        icon: Icons.logout_rounded,
        onPressed: () => _logout(context, ref),
      ),
      children: [
        AppHeader(
          title: 'Hi ${user?.firstName ?? 'there'}',
          subtitle: user?.email,
        ),
        context.vGap(24),
        const AppSuccessBanner(
          title: 'You\'re signed in',
          subtitle: 'Your session is saved on this device.',
        ),
      ],
    );
  }
}
