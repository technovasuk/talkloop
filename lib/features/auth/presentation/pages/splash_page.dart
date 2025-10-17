import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart' as fa;
import '../../infrastructure/firebase_auth_repository.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _loadingController;
  late Animation<double> _logoFadeAnimation;
  late Animation<double> _logoScaleAnimation;
  late Animation<double> _loadingRotationAnimation;
  Timer? _navigationTimer;
  Timer? _minDisplayTimer;
  bool _hasNavigated = false;
  bool _canNavigate = false;

  @override
  void initState() {
    super.initState();

    // Initialize animation controllers
    _logoController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _loadingController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    // Initialize animations
    _logoFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _logoScaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.2, 0.8, curve: Curves.elasticOut),
      ),
    );

    _loadingRotationAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _loadingController, curve: Curves.linear),
    );

    // Start animations
    _logoController.forward();
    _loadingController.repeat();

    // Set minimum display time for splash screen (2 seconds)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _minDisplayTimer = Timer(const Duration(seconds: 2), () {
        if (mounted) {
          _canNavigate = true;
          _checkAuthAndNavigate();
        }
      });
      
      // Fallback navigation after 4 seconds total
      _navigationTimer = Timer(const Duration(seconds: 4), () {
        if (mounted && !_hasNavigated) {
          _checkAuthAndNavigate();
        }
      });
    });
  }

  void _checkAuthAndNavigate() {
    if (!mounted || _hasNavigated || !_canNavigate) return;
    
    // Check the current auth state and navigate accordingly
    final currentAuthState = ref.read(authStateProvider);
    currentAuthState.when(
      data: (user) {
        if (user != null) {
          // User is authenticated - redirect to home
          _hasNavigated = true;
          context.go('/');
        } else {
          // User is not authenticated - redirect to sign in
          _hasNavigated = true;
          context.go('/sign-in');
        }
      },
      loading: () {
        // Still loading - redirect to sign in as fallback
        _hasNavigated = true;
        context.go('/sign-in');
      },
      error: (_, __) {
        // Error occurred - redirect to sign in
        _hasNavigated = true;
        context.go('/sign-in');
      },
    );
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _minDisplayTimer?.cancel();
    _logoController.dispose();
    _loadingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Listen to auth state changes and navigate accordingly
    ref.listen<AsyncValue<fa.User?>>(authStateProvider, (previous, next) {
      if (!mounted || _hasNavigated || !_canNavigate) return;
      
      next.when(
        data: (user) {
          if (user != null) {
            // User is authenticated - redirect to home
            _hasNavigated = true;
            context.go('/');
          } else {
            // User is not authenticated - redirect to sign in
            _hasNavigated = true;
            context.go('/sign-in');
          }
        },
        loading: () {
          // Still loading - wait for result
        },
        error: (_, __) {
          // Error occurred - redirect to sign in
          _hasNavigated = true;
          context.go('/sign-in');
        },
      );
    });

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors:
                Theme.of(context).brightness == Brightness.dark
                    ? [const Color(0xFF1A1A1A), const Color(0xFF2D2D2D)]
                    : [const Color(0xFFF8F9FA), const Color(0xFFE9ECEF)],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated Logo
              AnimatedBuilder(
                animation: _logoController,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _logoScaleAnimation.value,
                    child: Opacity(
                      opacity: _logoFadeAnimation.value,
                      child: Image.asset(
                        Theme.of(context).brightness == Brightness.dark
                            ? 'assets/images/logo_light.png'
                            : 'assets/images/logo_dark.png',
                        height:
                            Theme.of(context).brightness == Brightness.dark
                                ? 150
                                : 200,
                        width: 200,
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 48),

              // Animated Loading Indicator
              AnimatedBuilder(
                animation: _loadingRotationAnimation,
                builder: (context, child) {
                  return Transform.rotate(
                    angle: _loadingRotationAnimation.value * 2 * 3.14159,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Theme.of(
                            context,
                          ).primaryColor.withValues(alpha: 0.3),
                          width: 3,
                        ),
                      ),
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Theme.of(context).primaryColor,
                        ),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),

              const SizedBox(height: 8),

              // Subtitle with delayed fade animation
              AnimatedBuilder(
                animation: _logoController,
                builder: (context, child) {
                  return Opacity(
                    opacity: _logoFadeAnimation.value * 0.8,
                    child: Text(
                      'Your infinite conversation platform',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
