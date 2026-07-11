import 'package:flutter/material.dart';
import 'package:school_rfid_system/core/theme/app_colors.dart';
import 'package:school_rfid_system/core/theme/app_text_styles.dart';
import 'package:school_rfid_system/features/dashboard/domain/dashboard_model.dart';
import 'package:school_rfid_system/features/dashboard/presentation/bloc/dashboard_bloc.dart';

// ─────────────────────────────────────────────────────────
//  StatCard  (present / absent / late / unknown)
// ─────────────────────────────────────────────────────────
class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final String? badge;
  final bool isWide;
  final VoidCallback? onTap;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.badge,
    this.isWide = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      icon,
                      color: color,
                      size: 20,
                    ),
                  ),

                  if (badge != null) ...[
                    const SizedBox(width: 8),

                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: Text(
                              badge!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.labelSmall.copyWith(
                                color: color,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: AppTextStyles.displayMedium.copyWith(
                    fontSize: 24,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),

              const SizedBox(height: 4),

              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
// ─────────────────────────────────────────────────────────
//  AttendanceRateCard  (big circular gauge)
// ─────────────────────────────────────────────────────────
class AttendanceRateCard extends StatelessWidget {
  final double rate;       // 0.0 – 1.0
  final int    total;
  final int    present;

  const AttendanceRateCard({
    super.key,
    required this.rate,
    required this.total,
    required this.present,
  });

  @override
  Widget build(BuildContext context) {
    final percent = (rate * 100).toStringAsFixed(1);

    return Container(
      padding:    const EdgeInsets.symmetric(horizontal: 20,vertical: 16),
      decoration: BoxDecoration(
        color:        AppColors.bgCard,
        borderRadius: BorderRadius.circular(18),
        border:       Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          // Circular progress
          SizedBox(
            width:  84,
            height: 84,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value:           rate,
                  strokeWidth:     8,
                  backgroundColor: AppColors.border,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    rate >= 0.8
                        ? AppColors.success
                        : rate >= 0.6
                            ? AppColors.warning
                            : AppColors.error,
                  ),
                  strokeCap: StrokeCap.round,
                ),
                Center(
                  child: Text(
                    '$percent%',
                    style: AppTextStyles.titleMedium.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize:   15,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          // Text info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Today's Attendance",
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$present of $total students present',
                  style: AppTextStyles.bodyMedium,
                ),
                const SizedBox(height: 12),
                _LegendRow(
                  color: AppColors.success,
                  label: 'Present',
                  value: present,
                ),
                const SizedBox(height: 4),
                _LegendRow(
                  color: AppColors.error,
                  label: 'Absent',
                  value: total - present,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  final Color  color;
  final String label;
  final int    value;
  const _LegendRow({
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width:  8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: AppTextStyles.labelSmall),
        const Spacer(),
        Text(
          '$value',
          style: AppTextStyles.labelSmall.copyWith(
            color: AppColors.textPrimary, fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────
//  WeeklyBarChart  (pure Flutter — no external chart lib)
// ─────────────────────────────────────────────────────────
class WeeklyBarChart extends StatelessWidget {
  final List<WeeklyAttendance> data;

  const WeeklyBarChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final maxVal = data.fold<int>(
      0,
      (prev, e) => e.present > prev ? e.present : prev,
    ).toDouble();

    return Container(
      padding:    const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color:        AppColors.bgCard,
        borderRadius: BorderRadius.circular(18),
        border:       Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Text('Weekly Overview',
                style: AppTextStyles.titleMedium.copyWith(
                  fontWeight: FontWeight.w700,
                )),
              const Spacer(),
              _ChartLegend(),
            ],
          ),
          const SizedBox(height: 24),
          // Bars
          SizedBox(
            height: 130,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment:  MainAxisAlignment.spaceAround,
              children: data.map((d) {
                return _DayBarGroup(
                  data:   d,
                  maxVal: maxVal,
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          // Day labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: data.map((d) {
              return SizedBox(
                width: 36,
                child: Text(
                  d.day,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.textSecond,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _DayBarGroup extends StatelessWidget {
  final WeeklyAttendance data;
  final double           maxVal;

  const _DayBarGroup({required this.data, required this.maxVal});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _Bar(
            value:  data.present,
            maxVal: maxVal,
            color:  AppColors.primary,
            width:  10,
          ),
          const SizedBox(width: 3),
          _Bar(
            value:  data.absent,
            maxVal: maxVal,
            color:  AppColors.error.withValues(alpha: 0.7),
            width:  10,
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  final int    value;
  final double maxVal;
  final Color  color;
  final double width;

  const _Bar({
    required this.value,
    required this.maxVal,
    required this.color,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    final height = maxVal == 0 ? 0.0 : (value / maxVal) * 110;

    return Container(
      width:        width,
      height:       height,
      decoration: BoxDecoration(
        color:        color,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

class _ChartLegend extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _LegendDot(color: AppColors.primary,label: 'Present'),
        const SizedBox(width: 10),
        _LegendDot(color: AppColors.error.withValues(alpha: 0.7), label: 'Absent'),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color  color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8, height: 8,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 4),
        Text(label, style: AppTextStyles.labelSmall),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────
//  RecentScanTile
// ─────────────────────────────────────────────────────────
class RecentScanTile extends StatelessWidget {
  final RecentScan scan;
  final VoidCallback? onTap;

  const RecentScanTile({super.key, required this.scan, this.onTap});

  Color get _scanColor {
    switch (scan.scanType) {
      case ScanType.entry:   return AppColors.success;
      case ScanType.exit:    return AppColors.warning;
      case ScanType.unknown: return AppColors.error;
    }
  }

  IconData get _scanIcon {
    switch (scan.scanType) {
      case ScanType.entry:   return Icons.login_rounded;
      case ScanType.exit:    return Icons.logout_rounded;
      case ScanType.unknown: return Icons.warning_amber_rounded;
    }
  }

  String get _scanLabel {
    switch (scan.scanType) {
      case ScanType.entry:   return 'Entry';
      case ScanType.exit:    return 'Exit';
      case ScanType.unknown: return 'Unknown';
    }
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1)  return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24)   return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin:     const EdgeInsets.only(bottom: 10),
        padding:    const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color:        AppColors.bgCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: scan.isUnknown
                ? AppColors.error.withValues(alpha: 0.4)
                : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            // Avatar
            Container(
              width:  44,
              height: 44,
              decoration: BoxDecoration(
                color:        _scanColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _scanColor.withValues(alpha: 0.3)),
              ),
              child: scan.isUnknown
                  ? Icon(_scanIcon, color: _scanColor, size: 22)
                  : Center(
                      child: Text(
                        scan.studentName
                            .split(' ')
                            .map((w) => w[0])
                            .take(2)
                            .join(),
                        style: AppTextStyles.titleMedium.copyWith(
                          color: _scanColor, fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
            ),
            const SizedBox(width: 12),

            // Student info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    scan.studentName,
                    style: AppTextStyles.titleMedium.copyWith(
                      color: scan.isUnknown ? AppColors.error : AppColors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    scan.isUnknown
                        ? 'UID: ${scan.rollNumber} · ${scan.gate}'
                        : '${scan.rollNumber} · ${scan.className} · ${scan.gate}',
                    style: AppTextStyles.bodyMedium.copyWith(fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Badge + time
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color:        _scanColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_scanIcon, size: 11, color: _scanColor),
                      const SizedBox(width: 4),
                      Text(
                        _scanLabel,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: _scanColor, fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  _timeAgo(scan.scannedAt),
                  style: AppTextStyles.labelSmall,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
//  QuickActionGrid
// ─────────────────────────────────────────────────────────
class QuickActionGrid extends StatelessWidget {
  final List<QuickAction> actions;
  final void Function(QuickAction) onTap;

  const QuickActionGrid({
    super.key,
    required this.actions,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap:   true,
      physics:      const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount:   4,
        mainAxisSpacing:  10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.85,
      ),
      itemCount: actions.length,
      itemBuilder: (_, i) => _QuickActionItem(
        action: actions[i],
        onTap:  () => onTap(actions[i]),
      ),
    );
  }
}

class _QuickActionItem extends StatelessWidget {
  final QuickAction action;
  final VoidCallback onTap;

  const _QuickActionItem({required this.action, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color:        AppColors.bgCard,
          borderRadius: BorderRadius.circular(14),
          border:       Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width:  40,
              height: 40,
              decoration: BoxDecoration(
                color:        action.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(action.icon, color: action.color, size: 21),
            ),
            const SizedBox(height: 7),
            Text(
              action.label,
              textAlign: TextAlign.center,
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.textSecond, fontSize: 10.5,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
//  SectionHeader  (label + "See all" link)
// ─────────────────────────────────────────────────────────
class SectionHeader extends StatelessWidget {
  final String    title;
  final String?   actionLabel;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700),
        ),
        const Spacer(),
        if (actionLabel != null)
          GestureDetector(
            onTap: onAction,
            child: Text(
              actionLabel!,
              style: AppTextStyles.labelLarge.copyWith(color: AppColors.primary),
            ),
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────
//  AlertBanner  (unknown scan / security warning)
// ─────────────────────────────────────────────────────────
class AlertBanner extends StatelessWidget {
  final String   title;
  final String   subtitle;
  final Color    color;
  final IconData icon;
  final VoidCallback? onTap;

  const AlertBanner({
    super.key,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color:        color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border:       Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              width:  38,
              height: 38,
              decoration: BoxDecoration(
                color:  color.withValues(alpha: 0.15),
                shape:  BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                    style: AppTextStyles.titleMedium.copyWith(color: color)),
                  Text(subtitle, style: AppTextStyles.bodyMedium.copyWith(fontSize: 12)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: color, size: 20),
          ],
        ),
      ),
    );
  }
}

class DashboardStatGrid extends StatelessWidget {
  final List<StatCardData> stats;

  const DashboardStatGrid({
    super.key,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      itemCount: stats.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1,
      ),
      itemBuilder: (_, index) {
        final item = stats[index];

        return StatCard(
          label: item.label,
          value: item.value,
          icon: item.icon,
          color: item.color,
          badge: item.badge,
        );
      },
    );
  }
}

class DashboardData {

  static List<StatCardData> stats(DashboardLoaded state) {

    return [

      StatCardData(
        label: 'Present',
        value: '${state.stats.presentToday}',
        icon: Icons.check_circle_rounded,
        color: AppColors.success,
        badge: '+12 vs yesterday',
      ),

      StatCardData(
        label: 'Absent',
        value: '${state.stats.absentToday}',
        icon: Icons.cancel_rounded,
        color: AppColors.error,
        badge: '-8 vs yesterday',
      ),

      StatCardData(
        label: 'Late Arrivals',
        value: '${state.stats.lateToday}',
        icon: Icons.schedule_rounded,
        color: AppColors.warning,
      ),

      StatCardData(
        label: 'Active Devices',
        value: '${state.stats.activeDevices}',
        icon: Icons.router_rounded,
        color: AppColors.info,
        badge: 'Online',
      ),
    ];
  }

}

// Dashboard Quick Actions--
// Quick actions definition
class DashboardQuickActions {

  static const actions = [

    QuickAction(
      label: 'Add Student',
      icon: Icons.person_add_rounded,
      color: AppColors.primary,
      route: '/admin/students/add',
    ),
    QuickAction(
      label: 'RFID Cards',
      icon: Icons.credit_card_rounded,
      color: AppColors.info,
      route: '/admin/rfid',
    ),
    QuickAction(
      label: 'Reports',
      icon: Icons.bar_chart_rounded,
      color: AppColors.adminColor,
      route: '/admin/reports',
    ),
    QuickAction(
      label: 'Devices',
      icon: Icons.devices_rounded,
      color: AppColors.warning,
      route: '/admin/devices',
    ),
    QuickAction(
      label: 'Teachers',
      icon: Icons.school_rounded,
      color: AppColors.teacherColor,
      route: '/admin/teachers',
    ),
    QuickAction(
      label: 'Live Feed',
      icon: Icons.wifi_tethering_rounded,
      color: AppColors.error,
      route: '/admin/live',
    ),
    QuickAction(
      label: 'Security',
      icon: Icons.security_rounded,
      color: AppColors.parentColor,
      route: '/admin/security',
    ),
    QuickAction(
      label: 'Settings',
      icon: Icons.settings_rounded,
      color: AppColors.textHint,
      route: '/profile',
    ),
  ];

}