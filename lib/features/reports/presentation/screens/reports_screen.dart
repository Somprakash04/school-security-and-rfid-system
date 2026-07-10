// lib/features/reports/presentation/screens/reports_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_rfid_system/features/dashboard/presentation/widgets/dashboard_widgets.dart';
import 'package:school_rfid_system/features/reports/presentation/bloc/report_bloc.dart';
import 'package:school_rfid_system/features/reports/domain/report_model.dart';
import 'package:school_rfid_system/core/theme/app_colors.dart';
import 'package:school_rfid_system/core/theme/app_text_styles.dart';
import 'package:school_rfid_system/shared/widgets/shared_widgets.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    context.read<ReportBloc>().add(LoadReports());
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ReportBloc, ReportState>(
      listener: (context, state) {
        if (state is ReportExported) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Exported: ${state.path}'),
              backgroundColor: AppColors.info,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.bgDeep,
          appBar: AppBar(
            backgroundColor: AppColors.bgDeep,
            title: Text('Reports & Analytics', style: AppTextStyles.titleLarge),
            leading: const BackIconButton(),
            leadingWidth: 64,
            actions: [
              if (state is ReportLoaded) ...[
                _ExportButton(
                  isExporting: false,
                  onExport: (fmt) =>
                      context.read<ReportBloc>().add(ExportReport(fmt)),
                ),
                const SizedBox(width: 8),
              ],
            ],
            bottom: TabBar(
              controller: _tabCtrl,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textHint,
              indicatorColor: AppColors.primary,
              labelStyle: AppTextStyles.labelLarge.copyWith(
                fontWeight: FontWeight.w700,
              ),
              tabs: const [
                Tab(text: 'Overview'),
                Tab(text: 'By Class'),
              ],
            ),
          ),
          body: state is ReportLoading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                )
              : state is ReportLoaded
              ? TabBarView(
                  controller: _tabCtrl,
                  children: [
                    _OverviewTab(state: state),
                    _ClassTab(state: state),
                  ],
                )
              : const SizedBox.shrink(),
        );
      },
    );
  }
}

// ── Export button ────────────────────────────────────────
class _ExportButton extends StatelessWidget {
  final bool isExporting;
  final void Function(String) onExport;

  const _ExportButton({required this.isExporting, required this.onExport});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      color: AppColors.bgCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onSelected: onExport,
      itemBuilder: (_) => [
        _menuItem('csv', Icons.table_chart_rounded, 'Export CSV'),
        _menuItem('pdf', Icons.picture_as_pdf_rounded, 'Export PDF'),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            isExporting
                ? const SizedBox(
                    width: 13,
                    height: 13,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  )
                : const Icon(
                    Icons.ios_share_rounded,
                    size: 14,
                    color: AppColors.primary,
                  ),
            const SizedBox(width: 5),
            Text(
              'Export',
              style: AppTextStyles.labelLarge.copyWith(
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<String> _menuItem(String val, IconData icon, String label) =>
      PopupMenuItem<String>(
        value: val,
        child: Row(
          children: [
            Icon(icon, size: 16, color: AppColors.textSecond),
            const SizedBox(width: 10),
            Text(
              label,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      );
}

// ── Overview Tab ─────────────────────────────────────────
class _OverviewTab extends StatelessWidget {
  final ReportLoaded state;
  const _OverviewTab({required this.state});

  @override
  Widget build(BuildContext context) {
    final m = state.monthly;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Summary cards
        GridView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: .95,
          ),
          children: [
            StatCard(
              label: 'Avg Attendance',
              value: '${(m.avgAttendanceRate * 100).toStringAsFixed(1)}%',
              icon: Icons.bar_chart_rounded,
              color: AppColors.primary,
            ),
            StatCard(
              label: 'Total Students',
              value: '${m.totalStudents}',
              icon: Icons.people_rounded,
              color: AppColors.info,
            ),
            StatCard(
              label: 'Perfect Record',
              value: '${m.perfectAttendance}',
              icon: Icons.star_rounded,
              color: AppColors.success,
            ),
            StatCard(
              label: 'Below 75%',
              value: '${m.belowThreshold}',
              icon: Icons.warning_rounded,
              color: AppColors.error,
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Monthly bar chart
        _MonthlyChart(points: m.dailyPoints),
        const SizedBox(height: 20),

        // Attendance rate donut-style indicator
        _AttendanceGauge(rate: m.avgAttendanceRate, label: m.month),
      ],
    );
  }
}

// class _SummaryCard extends StatelessWidget {
//   final String label, value;
//   final IconData icon;
//   final Color color;
//
//   const _SummaryCard({
//     required this.label,
//     required this.value,
//     required this.icon,
//     required this.color,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: AppColors.bgCard,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: AppColors.border),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             width: 34,
//             height: 34,
//             decoration: BoxDecoration(
//               color: color.withValues(alpha: 0.12),
//               borderRadius: BorderRadius.circular(9),
//             ),
//             child: Icon(icon, size: 18, color: color),
//           ),
//           const Spacer(),
//           Text(
//             value,
//             style: AppTextStyles.headlineMedium.copyWith(color: color),
//           ),
//           Text(label, style: AppTextStyles.bodyMedium.copyWith(fontSize: 12)),
//         ],
//       ),
//     );
//   }
// }

class _MonthlyChart extends StatelessWidget {
  final List<DailyPoint> points;
  const _MonthlyChart({required this.points});

  @override
  Widget build(BuildContext context) {
    final maxVal = points
        .fold<int>(0, (p, e) => e.present > p ? e.present : p)
        .toDouble();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Monthly Attendance',
                style: AppTextStyles.titleMedium.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              _Dot(color: AppColors.primary, label: 'Present'),
              const SizedBox(width: 10),
              _Dot(color: AppColors.error.withOpacity(0.6), label: 'Absent'),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 100,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: points.map((p) {
                final h = maxVal == 0 ? 0.0 : (p.present / maxVal) * 90;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1.5),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          height: h,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(3),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('1', style: AppTextStyles.labelSmall),
              Text('${points.length ~/ 2}', style: AppTextStyles.labelSmall),
              Text('${points.length}', style: AppTextStyles.labelSmall),
            ],
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final Color color;
  final String label;
  const _Dot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: AppTextStyles.labelSmall),
      ],
    );
  }
}

class _AttendanceGauge extends StatelessWidget {
  final double rate;
  final String label;
  const _AttendanceGauge({required this.rate, required this.label});

  @override
  Widget build(BuildContext context) {
    final pct = (rate * 100).toStringAsFixed(1);
    final color = rate >= 0.85 ? AppColors.success : AppColors.warning;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            height: 90,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: rate,
                  strokeWidth: 10,
                  backgroundColor: AppColors.border,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                  strokeCap: StrokeCap.round,
                ),
                Center(
                  child: Text(
                    '$pct%',
                    style: AppTextStyles.titleMedium.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.titleMedium.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text('Average attendance rate', style: AppTextStyles.bodyMedium),
              const SizedBox(height: 8),
              StatusChip(
                label: rate >= 0.85 ? 'Good Standing' : 'Needs Attention',
                color: color,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── By Class Tab ─────────────────────────────────────────
class _ClassTab extends StatelessWidget {
  final ReportLoaded state;
  const _ClassTab({required this.state});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: state.classReports.length,
      itemBuilder: (_, i) => _ClassReportTile(report: state.classReports[i]),
    );
  }
}

class _ClassReportTile extends StatelessWidget {
  final ClassReport report;
  const _ClassReportTile({required this.report});

  @override
  Widget build(BuildContext context) {
    final color = report.attendanceRate >= 0.85
        ? AppColors.success
        : report.attendanceRate >= 0.70
        ? AppColors.warning
        : AppColors.error;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Center(
                  child: Text(
                    report.className.split(' ').last,
                    style: AppTextStyles.labelLarge.copyWith(
                      color: color,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report.className,
                      style: AppTextStyles.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${report.present}/${report.total} present',
                      style: AppTextStyles.bodyMedium.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              Text(
                '${(report.attendanceRate * 100).toStringAsFixed(0)}%',
                style: AppTextStyles.headlineMedium.copyWith(
                  color: color,
                  fontSize: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: report.attendanceRate,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 5,
            ),
          ),
        ],
      ),
    );
  }
}
