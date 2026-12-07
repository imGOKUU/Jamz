import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jamz/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:jamz/features/auth/presentation/screens/login_page.dart';
import 'package:jamz/features/auth/presentation/screens/sign_up_page.dart';
import 'package:jamz/features/auth/presentation/screens/sign_up_setup_page.dart';
import 'package:jamz/features/home/presentation/screens/home_page.dart';
import 'package:jamz/features/onboarding/presentation/screens/splash_screen.dart';
import 'package:jamz/features/onboarding/presentation/screens/welcome_page.dart';

abstract final class AppRoutes {
  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String signUp = '/sign-up';
  static const String signUpSetup = '/sign-up/setup';
  static const String home = '/home';

  /// Routes that need a signed-in user.
  static const Set<String> protected = {signUpSetup, home};
}

final appRouterProvider = Provider<GoRouter>((ref) {
  // Re-run redirects whenever the session changes (login, logout, 401).
  final ValueNotifier<int> sessionChanges = ValueNotifier(0);
  ref.listen(authSessionProvider, (_, __) => sessionChanges.value++);

  final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: sessionChanges,
    redirect: (context, state) {
      final session = ref.read(authSessionProvider);
      if (!session.hasValue) return null; // still restoring
      final bool signedIn = session.value != null;
      if (!signedIn && AppRoutes.protected.contains(state.matchedLocation)) {
        return AppRoutes.welcome;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const WelcomePage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.signUp,
        builder: (context, state) => const SignUpPage(),
        routes: [
          GoRoute(
            path: 'setup',
            builder: (context, state) => const SignUpSetupPage(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomePage(),
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    sessionChanges.dispose();
  });
  return router;
});
