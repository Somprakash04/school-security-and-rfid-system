// lib/features/dashboard/presentation/screens/main_shell.dart
//
// Wraps all role dashboards with a bottom navigation bar.
// Each role sees different nav items.
// `child` is provided by GoRouter's ShellRoute and represents
// the currently active route's screen.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_rfid_system/core/constants/app_constants.dart';
import 'package:school_rfid_system/core/theme/app_colors.dart';
import 'package:school_rfid_system/core/theme/app_text_styles.dart';
import 'package:school_rfid_system/features/auth/domain/user_model.dart';

class MainShell extends StatefulWidget {
  final UserRole role;
  final Widget child;
  const MainShell({super.key, required this.role, required this.child});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  // ── Route paths per nav index, keyed by role ──────────
  List<String> get _routes {
    switch (widget.role) {
      case UserRole.admin:
        return [
          RouteNames.adminDashboard,
          RouteNames.adminStudents,
          RouteNames.adminLiveFeed,
          RouteNames.adminReports,
          RouteNames.profile,
        ];
      case UserRole.teacher:
        return [
          RouteNames.teacherDashboard,
          RouteNames.teacherStudents,
          RouteNames.teacherAttendance,
          RouteNames.profile,
        ];
      case UserRole.parent:
        return [
          RouteNames.parentHome,
          RouteNames.parentHistory,
          RouteNames.notifications,
          RouteNames.profile,
        ];
      case UserRole.student:
        return [
          RouteNames.studentHome,
          RouteNames.studentAttendance,
          RouteNames.profile,
        ];
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncIndexWithLocation();
  }

  @override
  void didUpdateWidget(covariant MainShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncIndexWithLocation();
  }

  void _syncIndexWithLocation() {
    final location = GoRouterState.of(context).uri.path;
    final index = _routes.indexWhere((route) => location.startsWith(route));
    final nextIndex = index >= 0 ? index : 0;
    if (_currentIndex != nextIndex) {
      setState(() => _currentIndex = nextIndex);
    }
  }

  void _onNavTap(int index) {
    if (index < 0 || index >= _routes.length) return;
    setState(() => _currentIndex = index);
    context.go(_routes[index]);
  }

  // ── Nav config per role ──────────────────────────────
  List<_NavItem> get _navItems {
    switch (widget.role) {
      case UserRole.admin:
        return const [
          _NavItem(icon: Icons.dashboard_rounded, label: 'Dashboard'),
          _NavItem(icon: Icons.people_rounded, label: 'Students'),
          _NavItem(icon: Icons.wifi_tethering_rounded, label: 'Live Feed'),
          _NavItem(icon: Icons.bar_chart_rounded, label: 'Reports'),
          _NavItem(icon: Icons.settings_rounded, label: 'Settings'),
        ];
      case UserRole.teacher:
        return const [
          _NavItem(icon: Icons.dashboard_rounded, label: 'Dashboard'),
          _NavItem(icon: Icons.people_rounded, label: 'Students'),
          _NavItem(icon: Icons.edit_note_rounded, label: 'Attendance'),
          _NavItem(icon: Icons.person_rounded, label: 'Profile'),
        ];
      case UserRole.parent:
        return const [
          _NavItem(icon: Icons.home_rounded, label: 'Home'),
          _NavItem(icon: Icons.history_rounded, label: 'History'),
          _NavItem(icon: Icons.notifications_rounded, label: 'Alerts'),
          _NavItem(icon: Icons.person_rounded, label: 'Profile'),
        ];
      case UserRole.student:
        return const [
          _NavItem(icon: Icons.home_rounded, label: 'Home'),
          _NavItem(icon: Icons.calendar_today_rounded, label: 'Attendance'),
          _NavItem(icon: Icons.person_rounded, label: 'Profile'),
        ];
    }
  }

  Color get _roleColor {
    switch (widget.role) {
      case UserRole.admin:
        return AppColors.primary;
      case UserRole.teacher:
        return AppColors.teacherColor;
      case UserRole.parent:
        return AppColors.parentColor;
      case UserRole.student:
        return AppColors.studentColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDeep,
      body: widget.child,
      bottomNavigationBar: _AppBottomNav(
        items: _navItems,
        currentIndex: _currentIndex,
        activeColor: _roleColor,
        onTap: _onNavTap,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
//  Custom Bottom Navigation Bar
// ─────────────────────────────────────────────────────────
class _AppBottomNav extends StatelessWidget {
  final List<_NavItem> items;
  final int currentIndex;
  final Color activeColor;
  final ValueChanged<int> onTap;

  const _AppBottomNav({
    required this.items,
    required this.currentIndex,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        border: Border(top: BorderSide(color: AppColors.border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: List.generate(items.length, (i) {
              final isSelected = i == currentIndex;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(i),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? activeColor.withValues(alpha: 0.10)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          items[i].icon,
                          size: 22,
                          color: isSelected ? activeColor : AppColors.textHint,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          items[i].label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: isSelected
                                ? activeColor
                                : AppColors.textHint,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}
