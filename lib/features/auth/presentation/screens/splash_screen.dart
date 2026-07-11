// lib/features/auth/presentation/screens/splash_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_rfid_system/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_rfid_system/core/theme/app_colors.dart';
import 'package:school_rfid_system/core/theme/app_text_styles.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double>   _scaleAnim;
  late Animation<double>   _fadeAnim;
  late Animation<double>   _ringAnim;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 1800),
    );

    _scaleAnim = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve:  const Interval(0.0, 0.6, curve: Curves.easeIn),
      ),
    );
    _ringAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve:  const Interval(0.4, 1.0, curve: Curves.easeOut),
      ),
    );

    _controller.forward();
    // Navigation away from splash is handled automatically by GoRouter's
    // refreshListenable reacting to AuthBloc state changes dispatched in
    // EduGuardApp.initState. No manual navigation needed here.
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // GoRouter's refreshListenable listens to AuthBloc stream.
    // When CheckAuthStatus emits AuthAuthenticated or AuthUnauthenticated,
    // the router redirect fires automatically — no manual context.go needed.
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {},
      child: Scaffold(
        backgroundColor: AppColors.bgDeep,
        body: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Opacity(
                opacity: _fadeAnim.value,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // ── Animated Rings ──────────────────────────
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        // outer ring
                        Opacity(
                          opacity: _ringAnim.value * 0.15,
                          child: Container(
                            width:  220,
                            height: 220,
                            decoration: BoxDecoration(
                              shape:  BoxShape.circle,
                              border: Border.all(
                                color: AppColors.primary,
                                width: 1,
                              ),
                            ),
                          ),
                        ),
                        // mid ring
                        Opacity(
                          opacity: _ringAnim.value * 0.25,
                          child: Container(
                            width:  160,
                            height: 160,
                            decoration: BoxDecoration(
                              shape:  BoxShape.circle,
                              border: Border.all(
                                color: AppColors.primary,
                                width: 1,
                              ),
                            ),
                          ),
                        ),
                        // Logo mark
                        Transform.scale(
                          scale: _scaleAnim.value,
                          child: Container(
                            width:  88,
                            height: 88,
                            decoration: BoxDecoration(
                              color:        AppColors.primary,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color:   AppColors.primary.withValues(alpha: 0.4),
                                  blurRadius:   32,
                                  spreadRadius: 4,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.security_rounded,
                              color: AppColors.bgDark,
                              size:  44,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 36),

                    // ── App Name ────────────────────────────────
                    Text(
                      'EduGuard',
                      style: AppTextStyles.displayLarge.copyWith(
                        letterSpacing: -0.8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'SCHOOL SECURITY & ATTENDANCE',
                      style: AppTextStyles.labelSmall.copyWith(
                        letterSpacing: 0.18,
                        color: AppColors.textHint,
                      ),
                    ),

                    const SizedBox(height: 64),

                    // ── Loader dots ─────────────────────────────
                    _LoaderDots(progress: _ringAnim.value),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
//  Animated loader dots
// ─────────────────────────────────────────────────────────
class _LoaderDots extends StatefulWidget {
  final double progress;
  const _LoaderDots({required this.progress});

  @override
  State<_LoaderDots> createState() => _LoaderDotsState();
}

class _LoaderDotsState extends State<_LoaderDots>
    with TickerProviderStateMixin {
  late List<AnimationController> _dotControllers;

  @override
  void initState() {
    super.initState();
    _dotControllers = List.generate(3, (i) {
      final c = AnimationController(
        vsync:    this,
        duration: const Duration(milliseconds: 600),
      );
      Future.delayed(Duration(milliseconds: i * 180), () {
        if (mounted) c.repeat(reverse: true);
      });
      return c;
    });
  }

  @override
  void dispose() {
    for (final c in _dotControllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (i) {
        return AnimatedBuilder(
          animation: _dotControllers[i],
          builder: (_, __) {
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width:  8,
              height: 8,
              decoration: BoxDecoration(
                color:  AppColors.primary.withValues(
                  alpha: 0.3 + (_dotControllers[i].value * 0.7),
                ),
                shape:  BoxShape.circle,
              ),
            );
          },
        );
      }),
    );
  }
}
