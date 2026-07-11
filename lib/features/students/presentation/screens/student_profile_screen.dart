// lib/features/students/presentation/screens/student_profile_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/student_bloc.dart';
import '../widgets/student_widgets.dart';
import '../../domain/student_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import 'add_edit_student_screen.dart';
import 'assign_rfid_screen.dart';

class StudentProfileScreen extends StatefulWidget {
  final StudentModel student;
  const StudentProfileScreen({super.key, required this.student});

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Color get _statusColor {
    switch (widget.student.status) {
      case StudentStatus.active:
        return AppColors.success;
      case StudentStatus.inactive:
        return AppColors.error;
      case StudentStatus.graduated:
        return AppColors.info;
      case StudentStatus.transferred:
        return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDeep,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          _ProfileSliverHeader(
            student: widget.student,
            statusColor: _statusColor,
            onEdit: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BlocProvider.value(
                  value: context.read<StudentBloc>(),
                  child: AddEditStudentScreen(student: widget.student),
                ),
              ),
            ),
          ),
        ],
        body: Column(
          children: [
            // ── Tab Bar ──────────────────────────────────
            Container(
              color: AppColors.bgDeep,
              child: TabBar(
                controller: _tabCtrl,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textHint,
                indicatorColor: AppColors.primary,
                indicatorWeight: 2.5,
                labelStyle: AppTextStyles.labelLarge.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                unselectedLabelStyle: AppTextStyles.labelLarge,
                tabs: const [
                  Tab(text: 'Overview'),
                  Tab(text: 'Attendance'),
                  Tab(text: 'RFID Card'),
                ],
              ),
            ),

            // ── Tab Views ────────────────────────────────
            Expanded(
              child: TabBarView(
                controller: _tabCtrl,
                children: [
                  _OverviewTab(student: widget.student),
                  _AttendanceTab(student: widget.student),
                  _RFIDTab(student: widget.student),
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
//  Sliver header (hero card)
// ─────────────────────────────────────────────────────────
class _ProfileSliverHeader extends StatelessWidget {
  final StudentModel student;
  final Color statusColor;
  final VoidCallback onEdit;

  const _ProfileSliverHeader({
    required this.student,
    required this.statusColor,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      backgroundColor: AppColors.bgDeep,
      elevation: 0,
      leading: const BackIconButton(),
      leadingWidth: 64,
      actions: [
        IconButton(
          icon: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(
              Icons.edit_rounded,
              size: 16,
              color: AppColors.textSecond,
            ),
          ),
          onPressed: onEdit,
        ),
        const SizedBox(width: 8),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 0),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    StudentAvatar(student: student, size: 68),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            student.name,
                            style: AppTextStyles.headlineMedium.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${student.rollNumber} · Class ${student.className}',
                            style: AppTextStyles.bodyMedium,
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              StatusChip(
                                label: student.status.label,
                                color: statusColor,
                              ),
                              const SizedBox(width: 8),
                              StatusChip(
                                label: student.gender.name.toUpperCase(),
                                color: AppColors.textHint,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Quick stats row
                Row(
                  children: [
                    _QuickStat(
                      label: 'Grade',
                      value: '${student.grade}',
                      icon: Icons.school_rounded,
                    ),
                    _QuickStat(
                      label: 'Age',
                      value: '${student.age} yrs',
                      icon: Icons.cake_rounded,
                    ),
                    _QuickStat(
                      label: 'Attendance',
                      value:
                          '${(student.attendanceRate * 100).toStringAsFixed(0)}%',
                      icon: Icons.bar_chart_rounded,
                    ),
                    _QuickStat(
                      label: 'RFID',
                      value: student.rfidCard != null ? 'Assigned' : 'None',
                      icon: Icons.credit_card_rounded,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickStat extends StatelessWidget {
  final String label, value;
  final IconData icon;
  const _QuickStat({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Icon(icon, size: 16, color: AppColors.primary),
            const SizedBox(height: 4),
            Text(
              value,
              style: AppTextStyles.labelLarge.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(label, style: AppTextStyles.labelSmall),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
//  Tab 1 — Overview
// ─────────────────────────────────────────────────────────
class _OverviewTab extends StatelessWidget {
  final StudentModel student;
  const _OverviewTab({required this.student});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Personal info
        AppSectionCard(
          title: 'Personal Information',
          icon: Icons.person_rounded,
          children: [
            AppLabeledValueRow(label: 'Full Name', value: student.name),
            AppLabeledValueRow(
              label: 'Date of Birth',
              value: _formatDate(student.dateOfBirth),
            ),
            AppLabeledValueRow(label: 'Age', value: '${student.age} years'),
            AppLabeledValueRow(
              label: 'Gender',
              value: student.gender.name.toUpperCase(),
            ),
            AppLabeledValueRow(label: 'Address', value: student.address),
            AppLabeledValueRow(
              label: 'Enrolled',
              value: _formatDate(student.enrolledAt),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Academic info
        AppSectionCard(
          title: 'Academic Information',
          icon: Icons.school_rounded,
          children: [
            AppLabeledValueRow(label: 'Roll Number', value: student.rollNumber),
            AppLabeledValueRow(
              label: 'Class',
              value: 'Class ${student.className}',
            ),
            AppLabeledValueRow(label: 'Grade', value: 'Grade ${student.grade}'),
            AppLabeledValueRow(
              label: 'Section',
              value: 'Section ${student.section}',
            ),
            AppLabeledValueRow(label: 'Status', value: student.status.label),
          ],
        ),
        const SizedBox(height: 14),

        // Guardian info
        AppSectionCard(
          title: 'Guardian Information',
          icon: Icons.family_restroom_rounded,
          children: [
            AppLabeledValueRow(label: 'Name', value: student.guardian.name),
            AppLabeledValueRow(
              label: 'Relation',
              value: student.guardian.relation,
            ),
            AppLabeledValueRow(label: 'Phone', value: student.guardian.phone),
            if (student.guardian.email != null)
              AppLabeledValueRow(
                label: 'Email',
                value: student.guardian.email!,
              ),
          ],
        ),
      ],
    );
  }

  String _formatDate(DateTime dt) {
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
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }
}

// ─────────────────────────────────────────────────────────
//  Tab 2 — Attendance History
// ─────────────────────────────────────────────────────────
class _AttendanceTab extends StatelessWidget {
  final StudentModel student;
  const _AttendanceTab({required this.student});

  static final _mockLogs = [
    _AttLog(
      date: 'Mon, Jun 09',
      entry: '7:52 AM',
      exit: '3:28 PM',
      status: AttendanceStatus.present,
    ),
    _AttLog(
      date: 'Fri, Jun 06',
      entry: '8:10 AM',
      exit: '3:30 PM',
      status: AttendanceStatus.late,
    ),
    _AttLog(
      date: 'Thu, Jun 05',
      entry: '7:48 AM',
      exit: '3:25 PM',
      status: AttendanceStatus.present,
    ),
    _AttLog(
      date: 'Wed, Jun 04',
      entry: '—',
      exit: '—',
      status: AttendanceStatus.absent,
    ),
    _AttLog(
      date: 'Tue, Jun 03',
      entry: '7:55 AM',
      exit: '3:30 PM',
      status: AttendanceStatus.present,
    ),
    _AttLog(
      date: 'Mon, Jun 02',
      entry: '7:50 AM',
      exit: '3:32 PM',
      status: AttendanceStatus.present,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Summary row
        ResponsiveWrapGrid(
          minItemWidth: 74,
          children: [
            MetricStatCard(
              value: '${(student.attendanceRate * 100).toStringAsFixed(0)}%',
              label: 'Overall',
              color: student.attendanceRate >= 0.85
                  ? AppColors.success
                  : AppColors.warning,
              valueFontSize: 20,
            ),
            const MetricStatCard(
              value: '18',
              label: 'Present',
              color: AppColors.success,
              valueFontSize: 20,
            ),
            const MetricStatCard(
              value: '2',
              label: 'Absent',
              color: AppColors.error,
              valueFontSize: 20,
            ),
            const MetricStatCard(
              value: '1',
              label: 'Late',
              color: AppColors.warning,
              valueFontSize: 20,
            ),
          ],
        ),
        const SizedBox(height: 20),

        Text(
          'Recent Logs',
          style: AppTextStyles.titleMedium.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),

        ..._mockLogs.map((log) => _AttendanceLogTile(log: log)),
      ],
    );
  }
}

class _AttLog {
  final String date, entry, exit;
  final AttendanceStatus status;
  const _AttLog({
    required this.date,
    required this.entry,
    required this.exit,
    required this.status,
  });
}

class _AttendanceLogTile extends StatelessWidget {
  final _AttLog log;
  const _AttendanceLogTile({required this.log});

  Color get _color {
    switch (log.status) {
      case AttendanceStatus.present:
        return AppColors.success;
      case AttendanceStatus.absent:
        return AppColors.error;
      case AttendanceStatus.late:
        return AppColors.warning;
      case AttendanceStatus.holiday:
        return AppColors.info;
    }
  }

  String get _statusLabel {
    switch (log.status) {
      case AttendanceStatus.present:
        return 'Present';
      case AttendanceStatus.absent:
        return 'Absent';
      case AttendanceStatus.late:
        return 'Late';
      case AttendanceStatus.holiday:
        return 'Holiday';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 44,
            decoration: BoxDecoration(
              color: _color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  log.date,
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.login_rounded,
                      size: 13,
                      color: AppColors.textHint,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      log.entry,
                      style: AppTextStyles.bodyMedium.copyWith(fontSize: 12),
                    ),
                    const SizedBox(width: 12),
                    Icon(
                      Icons.logout_rounded,
                      size: 13,
                      color: AppColors.textHint,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      log.exit,
                      style: AppTextStyles.bodyMedium.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
          StatusChip(label: _statusLabel, color: _color),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
//  Tab 3 — RFID Card
// ─────────────────────────────────────────────────────────
class _RFIDTab extends StatelessWidget {
  final StudentModel student;
  const _RFIDTab({required this.student});

  @override
  Widget build(BuildContext context) {
    final card = student.rfidCard;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (card != null) ...[
          // Active card display
          _RFIDCardDisplay(card: card),
          const SizedBox(height: 20),

          // Card details
          AppSectionCard(
            title: 'Card Details',
            icon: Icons.credit_card_rounded,
            children: [
              AppLabeledValueRow(label: 'Card UID', value: card.formattedUid),
              AppLabeledValueRow(
                label: 'Status',
                value: card.isActive ? 'Active' : 'Inactive',
              ),
              AppLabeledValueRow(
                label: 'Assigned On',
                value: _fmt(card.assignedAt),
              ),
              if (card.expiresAt != null)
                AppLabeledValueRow(
                  label: 'Expires',
                  value: _fmt(card.expiresAt!),
                ),
            ],
          ),
          const SizedBox(height: 24),

          // Actions
          Container(
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                _ActionTile(
                  icon: Icons.swap_horiz_rounded,
                  label: 'Replace Card',
                  color: AppColors.warning,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: context.read<StudentBloc>(),
                        child: AssignRFIDScreen(student: student),
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1),
                _ActionTile(
                  icon: Icons.block_rounded,
                  label: 'Unassign Card',
                  color: AppColors.error,
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => AppConfirmDialog(
                        title: 'Unassign Card',
                        message:
                            'Remove the RFID card from ${student.name}? They will not be able to scan until a new card is assigned.',
                        confirmLabel: 'Unassign',
                        onConfirm: () => context.read<StudentBloc>().add(
                          UnassignRFIDCard(student.id),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ] else ...[
          // No card assigned
          _NoCardView(
            student: student,
            onAssign: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BlocProvider.value(
                  value: context.read<StudentBloc>(),
                  child: AssignRFIDScreen(student: student),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  String _fmt(DateTime dt) {
    const m = [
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
    return '${dt.day} ${m[dt.month - 1]} ${dt.year}';
  }
}

class _RFIDCardDisplay extends StatelessWidget {
  final RFIDCard card;
  const _RFIDCardDisplay({required this.card});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary.withOpacity(0.25), AppColors.bgCard],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withOpacity(0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.credit_card_rounded,
                color: AppColors.primary,
                size: 28,
              ),
              const Spacer(),
              StatusChip(
                label: card.isActive ? 'Active' : 'Inactive',
                color: card.isActive ? AppColors.success : AppColors.error,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'RFID Card',
            style: AppTextStyles.bodyMedium.copyWith(
              fontSize: 11,
              letterSpacing: 0.1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            card.formattedUid,
            style: AppTextStyles.headlineMedium.copyWith(
              fontFamily: 'monospace',
              letterSpacing: 3,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 14),
            Text(
              label,
              style: AppTextStyles.titleMedium.copyWith(color: color),
            ),
            const Spacer(),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppColors.textHint,
            ),
          ],
        ),
      ),
    );
  }
}

class _NoCardView extends StatelessWidget {
  final StudentModel student;
  final VoidCallback onAssign;
  const _NoCardView({required this.student, required this.onAssign});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 40),
        Center(
          child: Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(
              Icons.credit_card_off_rounded,
              size: 40,
              color: AppColors.textHint,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text('No RFID Card Assigned', style: AppTextStyles.headlineMedium),
        const SizedBox(height: 8),
        Text(
          '${student.name} doesn\'t have an RFID card yet.\n'
          'Assign a card to enable attendance tracking.',
          style: AppTextStyles.bodyMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: 200,
          child: PrimaryButton(
            label: 'Assign RFID Card',
            icon: Icons.add_card_rounded,
            onPressed: onAssign,
          ),
        ),
      ],
    );
  }
}
