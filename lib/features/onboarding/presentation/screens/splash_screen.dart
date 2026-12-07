import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jamz/app/router/app_router.dart';
import 'package:jamz/features/auth/presentation/providers/auth_session_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;
  late AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _scaleAnimation = CurvedAnimation(
      parent: _scaleController,
      curve: Curves.easeInOutBack,
    );

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    Future.delayed(const Duration(milliseconds: 300), () {
      _scaleController.forward();
    });
    _continue();
  }

  /// Waits for the splash animation and the saved session, then routes to
  /// home (still signed in) or the welcome page.
  Future<void> _continue() async {
    final Future<void> minimumDisplay =
        Future<void>.delayed(const Duration(seconds: 10));
    final user = await ref.read(authSessionProvider.future);
    await minimumDisplay;
    if (!mounted) return;
    context.go(user != null ? AppRoutes.home : AppRoutes.welcome);
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            colors: [Color(0xFF562631), Color(0xFF1a0e20)],
            radius: 1.0,
            center: Alignment.center,
          ),
        ),
        child: Center(
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: AnimatedBuilder(
              animation: _glowController,
              builder: (context, child) {
                return Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: Colors.pinkAccent.withValues(
                          alpha: 0.6 + (_glowController.value * 0.4),
                        ),
                        blurRadius: 30 + (_glowController.value * 20),
                        spreadRadius: 3 + (_glowController.value * 5),
                      ),
                    ],
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: Card(
                    elevation: 10,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(40),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(40),
                      child: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF555267), Color(0xFF040506)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Center(
                          child: Image.asset(
                            'lib/assets/images/logo.png',
                            width: 150,
                            height: 150,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
