import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_rfid_system/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_rfid_system/features/auth/domain/user_model.dart';
import 'package:school_rfid_system/features/auth/presentation/screens/splash_screen.dart';
import 'package:school_rfid_system/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:school_rfid_system/features/auth/presentation/screens/login_screen.dart';
import 'package:school_rfid_system/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:school_rfid_system/features/auth/presentation/screens/otp_screen.dart';
import 'package:school_rfid_system/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:school_rfid_system/features/dashboard/presentation/screens/main_shell.dart';
import 'package:school_rfid_system/features/dashboard/presentation/screens/admin_dashboard_screen.dart';
import 'package:school_rfid_system/features/students/presentation/screens/student_list_screen.dart';
import 'package:school_rfid_system/features/students/presentation/screens/add_edit_student_screen.dart';
import 'package:school_rfid_system/features/attendance/presentation/screens/live_feed_screen.dart';
import 'package:school_rfid_system/features/attendance/presentation/screens/mark_attendance_screen.dart';
import 'package:school_rfid_system/features/attendance/presentation/screens/attendance_log_screen.dart';
import 'package:school_rfid_system/features/reports/presentation/screens/reports_screen.dart';
import 'package:school_rfid_system/features/security/presentation/screens/security_screen.dart';
import 'package:school_rfid_system/features/devices/presentation/screens/devices_screen.dart';
import 'package:school_rfid_system/features/notifications/presentation/screens/notification_screen.dart';
import 'package:school_rfid_system/features/profile/presentation/screens/profile_screen.dart';
import 'package:school_rfid_system/core/constants/app_constants.dart';
import 'package:school_rfid_system/core/theme/app_colors.dart';
import 'package:school_rfid_system/core/theme/app_text_styles.dart';

// ─────────────────────────────────────────────────────────
//  GoRouterRefreshStream — rebuilds router on BLoC state change
// ─────────────────────────────────────────────────────────
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _sub = stream.listen((_) => notifyListeners());
  }
  late final dynamic _sub;
  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

// ─────────────────────────────────────────────────────────
//  AppRouter
// ─────────────────────────────────────────────────────────
class AppRouter {
  AppRouter._();

  static GoRouter createRouter(AuthBloc authBloc) {
    return GoRouter(
      initialLocation: RouteNames.splash,
      debugLogDiagnostics: true,
      refreshListenable: GoRouterRefreshStream(authBloc.stream),

      // ── Global redirect guard ──────────────────────────
      redirect: (context, state) {
        final authState    = authBloc.state;
        final isAuth       = authState is AuthAuthenticated;
        final isLoading    = authState is AuthLoading || authState is AuthInitial;
        final loc          = state.matchedLocation;

        final isAuthRoute   = loc.startsWith('/auth');
        final isSplash      = loc == RouteNames.splash;
        final isOnboarding  = loc == RouteNames.onboarding;

        // 1. Still initialising — stay on splash no matter what
        if (isLoading) return isSplash ? null : RouteNames.splash;

        // 2. Authenticated — leave splash/onboarding/auth screens
        if (isAuth) {
          if (isSplash || isOnboarding || isAuthRoute) {
            return _homeForRole((authState as AuthAuthenticated).user.role);
          }
          return null;
        }

        // 3. Unauthenticated
        // Auth check finished and no token found → go to onboarding
        if (isSplash) return RouteNames.onboarding;
        // Onboarding / any auth screen → allow
        if (isOnboarding || isAuthRoute) return null;
        // Any other protected screen → push to login
        return RouteNames.login;
      },

      routes: [

        // ── Splash ─────────────────────────────────────
        GoRoute(
          path:    RouteNames.splash,
          name:    'splash',
          builder: (_, _) => const SplashScreen(),
        ),

        // ── Onboarding ─────────────────────────────────
        GoRoute(
          path:    RouteNames.onboarding,
          name:    'onboarding',
          builder: (_, _) => const OnboardingScreen(),
        ),

        // ── Auth routes ─────────────────────────────────
        GoRoute(
          path:    RouteNames.login,
          name:    'login',
          builder: (_, _) => const LoginScreen(),
        ),
        GoRoute(
          path:    RouteNames.forgotPassword,
          name:    'forgot-password',
          builder: (_, _) => const ForgotPasswordScreen(),
        ),
        GoRoute(
          path:    RouteNames.otp,
          name:    'otp',
          builder: (_, state) {
            final email   = state.uri.queryParameters['email'] ?? '';
            final purpose = state.uri.queryParameters['purpose'] ?? 'reset';
            return OtpScreen(
              email:      email,
              otpPurpose: purpose == 'reset'
                  ? OtpPurpose.passwordReset
                  : OtpPurpose.phoneVerification,
            );
          },
        ),
        GoRoute(
          path:    RouteNames.resetPassword,
          name:    'reset-password',
          builder: (_, state) => ResetPasswordScreen(
            email: state.uri.queryParameters['email'] ?? '',
            otp:   state.uri.queryParameters['otp']   ?? '',
          ),
        ),

        // ── Admin shell ─────────────────────────────────
        ShellRoute(
          builder: (context, routerState, child) => MainShell(
            role:  UserRole.admin,
            child: child,
          ),
          routes: [
            GoRoute(
              path:    RouteNames.adminDashboard,
              name:    'admin-dashboard',
              builder: (_, __) => const AdminDashboardScreen(),
            ),
            GoRoute(
              path:    RouteNames.adminStudents,
              name:    'admin-students',
              builder: (_, __) => const StudentListScreen(),
              routes: [
                GoRoute(
                  path:    'add',
                  name:    'admin-add-student',
                  builder: (_, _) => const AddEditStudentScreen(),
                ),
              ],
            ),
            GoRoute(
              path:    RouteNames.adminLiveFeed,
              name:    'admin-live',
              builder: (_, _) => const LiveFeedScreen(),
            ),
            GoRoute(
              path:    RouteNames.adminReports,
              name:    'admin-reports',
              builder: (_, _) => const ReportsScreen(),
            ),
            GoRoute(
              path:    RouteNames.adminDevices,
              name:    'admin-devices',
              builder: (_, _) => const DevicesScreen(),
            ),
            GoRoute(
              path:    RouteNames.adminSecurity,
              name:    'admin-security',
              builder: (_, __) => const SecurityScreen(),
            ),
          ],
        ),

        // ── Teacher shell ───────────────────────────────
        ShellRoute(
          builder: (context, routerState, child) => MainShell(
            role:  UserRole.teacher,
            child: child,
          ),
          routes: [
            GoRoute(
              path:    RouteNames.teacherDashboard,
              name:    'teacher-dashboard',
              builder: (_, _) => const LiveFeedScreen(),
            ),
            GoRoute(
              path:    RouteNames.teacherAttendance,
              name:    'teacher-attendance',
              builder: (_, _) => const MarkAttendanceScreen(
                className: 'Class 8-B',
              ),
            ),
            GoRoute(
              path:    RouteNames.teacherStudents,
              name:    'teacher-students',
              builder: (_, _) => const StudentListScreen(),
            ),
          ],
        ),

        // ── Parent shell ────────────────────────────────
        ShellRoute(
          builder: (context, routerState, child) => MainShell(
            role:  UserRole.parent,
            child: child,
          ),
          routes: [
            GoRoute(
              path:    RouteNames.parentHome,
              name:    'parent-home',
              builder: (_, _) => const LiveFeedScreen(),
            ),
            GoRoute(
              path:    RouteNames.parentHistory,
              name:    'parent-history',
              builder: (_, __) => const AttendanceLogScreen(),
            ),
          ],
        ),

        // ── Student shell ───────────────────────────────
        ShellRoute(
          builder: (context, routerState, child) => MainShell(
            role:  UserRole.student,
            child: child,
          ),
          routes: [
            GoRoute(
              path:    RouteNames.studentHome,
              name:    'student-home',
              builder: (_, _) => const AttendanceLogScreen(),
            ),
          ],
        ),

        // ── Common routes (all roles) ───────────────────
        GoRoute(
          path:    RouteNames.notifications,
          name:    'notifications',
          builder: (_, _) => const NotificationScreen(),
          routes: [
            GoRoute(
              path:    'settings',
              name:    'notif-settings',
              builder: (_, _) => const NotificationSettingsScreen(),
            ),
          ],
        ),
        GoRoute(
          path:    RouteNames.profile,
          name:    'profile',
          builder: (_, _) => const ProfileScreen(),
        ),
      ],

      // ── Error page ─────────────────────────────────────
      errorBuilder: (context, state) => Scaffold(
        backgroundColor: AppColors.bgDeep,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline_rounded,
                size: 64, color: AppColors.error),
              const SizedBox(height: 16),
              Text('Page not found', style: AppTextStyles.headlineMedium),
              const SizedBox(height: 8),
              Text(state.error?.message ?? '',
                style: AppTextStyles.bodyMedium),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.go(RouteNames.splash),
                child: const Text('Go Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _homeForRole(UserRole role) {
    switch (role) {
      case UserRole.admin:   return RouteNames.adminDashboard;
      case UserRole.teacher: return RouteNames.teacherDashboard;
      case UserRole.parent:  return RouteNames.parentHome;
      case UserRole.student: return RouteNames.studentHome;
    }
  }
}
