import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:school_rfid_system/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:school_rfid_system/features/dashboard/presentation/widgets/dashboard_widgets.dart';
import 'package:school_rfid_system/core/theme/app_colors.dart';
import 'package:school_rfid_system/core/theme/app_text_styles.dart';
import 'package:school_rfid_system/shared/widgets/shared_widgets.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    context.read<DashboardBloc>().add(LoadDashboard());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDeep,
      body: BlocBuilder<DashboardBloc, DashboardState>(
        builder: (context, state) {
          return RefreshIndicator(
            onRefresh: () async {
              context.read<DashboardBloc>().add(RefreshDashboard());
              await Future.delayed(const Duration(milliseconds: 900));
            },
            color: AppColors.primary,
            backgroundColor: AppColors.bgCard,
            child: CustomScrollView(
              slivers: [
                // ── App Bar ────────────────────────────────────
                _AdminSliverAppBar(
                  isRefreshing: state is DashboardLoaded && state.isRefreshing,
                ),

                if (state is DashboardLoading)
                  const SliverFillRemaining(
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                  )
                else if (state is DashboardError)
                  SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.cloud_off_rounded,
                            size: 48,
                            color: AppColors.textHint,
                          ),
                          const SizedBox(height: 16),
                          Text(state.message, style: AppTextStyles.bodyMedium),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: 160,
                            child: PrimaryButton(
                              label: 'Retry',
                              onPressed: () => context
                                  .read<DashboardBloc>()
                                  .add(LoadDashboard()),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (state is DashboardLoaded)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        // ── Unknown scan alert ─────────────────
                        if (state.stats.unknownScansToday > 0) ...[
                          AlertBanner(
                            title:
                                '${state.stats.unknownScansToday} Unknown Card Scans',
                            subtitle:
                                'Unregistered RFID card detected today · Tap to review',
                            color: AppColors.error,
                            icon: Icons.warning_amber_rounded,
                            onTap: () {
                              context.push('/admin/security');
                            },
                          ),
                          const SizedBox(height: 16),
                        ],

                        // ── Attendance rate card ───────────────
                        AttendanceRateCard(
                          rate: state.stats.attendanceRate,
                          total: state.stats.totalStudents,
                          present: state.stats.presentToday,
                        ),

                        // ── Stat cards grid ────────────────────
                        DashboardStatGrid(
                          stats: DashboardData.stats(state),
                        ),
                        const SizedBox(height: 20),
                        // ── Weekly chart ───────────────────────
                        WeeklyBarChart(data: state.weeklyData),
                        const SizedBox(height: 20),
                        // ── Quick actions ──────────────────────
                        const SectionHeader(title: 'Quick Actions'),
                        QuickActionGrid(
                          actions: DashboardQuickActions.actions,
                          onTap: (action) => context.push(action.route),
                        ),
                        const SizedBox(height: 20),
                        // ── Recent scans ───────────────────────
                        SectionHeader(
                          title: 'Recent Scans',
                          actionLabel: 'See All',
                          onAction: () {
                            context.push('/admin/attendance');
                          },
                        ),
                        const SizedBox(height: 14),
                        ...state.recentScans.map(
                          (scan) => RecentScanTile(
                            scan: scan,
                            onTap: () {
                              context.push('/admin/scan/${scan.id}');
                            },
                          ),
                        ),
                      ]),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
//  Sliver App Bar
// ─────────────────────────────────────────────────────────
class _AdminSliverAppBar extends StatelessWidget {
  final bool isRefreshing;
  const _AdminSliverAppBar({required this.isRefreshing});

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  String get _todayLabel {
    final now = DateTime.now();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${days[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';
  }

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 140,
      floating: false,
      pinned: true,
      backgroundColor: AppColors.bgDeep,
      elevation: 0,
      automaticallyImplyLeading: false,
      flexibleSpace: FlexibleSpaceBar(
        background: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Logo mark
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Icon(
                        Icons.security_rounded,
                        color: AppColors.bgDark,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'EduGuard',
                          style: AppTextStyles.titleLarge.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Admin Panel',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    if (isRefreshing)
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      ),
                    const SizedBox(width: 8),
                    // Notification bell
                    Stack(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.bgCard,
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: const Icon(
                            Icons.notifications_outlined,
                            size: 20,
                            color: AppColors.textSecond,
                          ),
                        ),
                        Positioned(
                          top: 6,
                          right: 7,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.error,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(_greeting, style: AppTextStyles.bodyMedium),
                Row(
                  children: [
                    Text(
                      'Bright Future School',
                      style: AppTextStyles.headlineMedium,
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.bgCard,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        _todayLabel,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.textSecond,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: AppColors.border),
      ),
    );
  }
}
