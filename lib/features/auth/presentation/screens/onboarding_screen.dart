// lib/features/auth/presentation/screens/onboarding_screen.dart

import 'package:flutter/material.dart';
import 'package:school_rfid_system/core/theme/app_button_type.dart';
import 'package:school_rfid_system/features/auth/presentation/screens/login_screen.dart';
import 'package:school_rfid_system/core/constants/app_colors.dart';
import 'package:school_rfid_system/core/constants/app_text_styles.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const List<_OnboardPage> _pages = [
    _OnboardPage(
      icon:     Icons.nfc_rounded,
      title:    'Instant RFID\nAttendance',
      subtitle: 'Students tap their RFID card at the gate. Attendance is marked automatically in under a second.',
      tag:      'SMART ATTENDANCE',
    ),
    _OnboardPage(
      icon:     Icons.notifications_active_rounded,
      title:    'Real-Time\nParent Alerts',
      subtitle: 'Parents receive an instant push notification every time their child enters or exits school.',
      tag:      'LIVE NOTIFICATIONS',
    ),
    _OnboardPage(
      icon:     Icons.security_rounded,
      title:    'Complete\nSchool Security',
      subtitle: 'Unknown card scans trigger instant security alerts. Full audit logs for every entry and exit.',
      tag:      'SECURITY FIRST',
    ),
  ];

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve:    Curves.easeInOut,
      );
    } else {
      _goToLogin();
    }
  }

  void _goToLogin() {
    // context.go('/auth/login');
    // Navigator.of(context).pushReplacementNamed('/auth/login');
    Navigator.pushReplacement(context, MaterialPageRoute(builder:
        (_) => const LoginScreen()));
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDeep,
      body: SafeArea(
        child: Column(
          children: [
            // ── Skip button ────────────────────────────────
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 24, top: 16),
                child: TextButton(
                  onPressed: _goToLogin,
                  child: Text(
                    'Skip',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ),

            // ── Pages ──────────────────────────────────────
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemCount:     _pages.length,
                itemBuilder:   (_, i) => _OnboardPageView(page: _pages[i]),
              ),
            ),

            // ── Indicators + Buttons ───────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 36),
              child: Column(
                children: [
                  // Dot indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _pages.length,
                          (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width:  _currentPage == i ? 24 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: _currentPage == i
                              ? AppColors.primary
                              : AppColors.border,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  PrimaryButton(
                    label:     _currentPage == _pages.length - 1
                        ? 'Get Started'
                        : 'Next',
                    icon:      _currentPage == _pages.length - 1
                        ? Icons.check_rounded
                        : Icons.arrow_forward_rounded,
                    onPressed: _nextPage,
                  ),

                  if (_currentPage < _pages.length - 1) ...[
                    const SizedBox(height: 12),
                    SecondaryButton(
                      label:     'Sign In Instead',
                      onPressed: _goToLogin,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
//  Single Onboard Page
// ─────────────────────────────────────────────────────────
class _OnboardPageView extends StatelessWidget {
  final _OnboardPage page;
  const _OnboardPageView({required this.page});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // ── Illustration card ──────────────────────────
          Container(
            width:  180,
            height: 180,
            decoration: BoxDecoration(
              color:        AppColors.bgCard,
              borderRadius: BorderRadius.circular(40),
              border:       Border.all(color: AppColors.borderLight),
              boxShadow: [
                BoxShadow(
                  color:        AppColors.primary.withValues(alpha: 0.12),
                  blurRadius:   48,
                  spreadRadius: 4,
                  offset:       const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(
              page.icon,
              size:  72,
              color: AppColors.primary,
            ),
          ),

          const SizedBox(height: 48),

          // ── Tag ────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color:        AppColors.primaryDim,
              borderRadius: BorderRadius.circular(100),
              border:       Border.all(color: AppColors.primaryGlow),
            ),
            child: Text(
              page.tag,
              style: AppTextStyles.labelSmall.copyWith(
                color:         AppColors.primary,
                letterSpacing: 0.14,
                fontWeight:    FontWeight.w700,
              ),
            ),
          ),

          const SizedBox(height: 20),

          // ── Title ──────────────────────────────────────
          Text(
            page.title,
            textAlign: TextAlign.center,
            style:     AppTextStyles.displayMedium,
          ),

          const SizedBox(height: 16),

          // ── Subtitle ───────────────────────────────────
          Text(
            page.subtitle,
            textAlign: TextAlign.center,
            style:     AppTextStyles.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _OnboardPage {
  final IconData icon;
  final String   title;
  final String   subtitle;
  final String   tag;

  const _OnboardPage({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.tag,
  });
}