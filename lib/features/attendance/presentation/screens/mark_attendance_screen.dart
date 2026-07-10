// lib/features/attendance/presentation/screens/mark_attendance_screen.dart
//
// Used by Teachers to manually mark attendance for their class.
// Shown when RFID isn't available or for corrections.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/attendance_bloc.dart';
import '../widgets/attendance_widgets.dart';
import '../../domain/attendance_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/shared_widgets.dart';

class MarkAttendanceScreen extends StatefulWidget {
  final String className;
  const MarkAttendanceScreen({super.key, required this.className});

  @override
  State<MarkAttendanceScreen> createState() => _MarkAttendanceScreenState();
}

class _MarkAttendanceScreenState extends State<MarkAttendanceScreen> {
  // Local state for marking — each student can be toggled before submitting
  final Map<int, AttendanceStatus> _statusMap = {};
  bool _isSubmitting = false;

  // Mock student list for this class
  static final _classStudents = AttendanceRecord.mockDailyLog;

  @override
  void initState() {
    super.initState();
    // Pre-fill with existing values
    for (final r in _classStudents) {
      _statusMap[r.studentId] = r.status;
    }
  }

  int get _presentCount => _statusMap.values
      .where((s) => s == AttendanceStatus.present || s == AttendanceStatus.late)
      .length;
  int get _absentCount => _statusMap.values
      .where((s) => s == AttendanceStatus.absent)
      .length;

  void _markAll(AttendanceStatus status) {
    setState(() {
      for (final k in _statusMap.keys) {
        _statusMap[k] = status;
      }
    });
  }

  Future<void> _submit() async {
    setState(() => _isSubmitting = true);
    for (final entry in _statusMap.entries) {
      context.read<AttendanceBloc>().add(
        MarkManualAttendance(studentId: entry.key, status: entry.value),
      );
    }
    await Future.delayed(const Duration(milliseconds: 800));
    if (mounted) {
      setState(() => _isSubmitting = false);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:         Text('Attendance saved successfully'),
          backgroundColor: AppColors.success,
          behavior:        SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDeep,
      appBar: AppBar(
        backgroundColor: AppColors.bgDeep,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Mark Attendance', style: AppTextStyles.titleLarge),
            Text(widget.className,
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.teacherColor,
              )),
          ],
        ),
        leading: const BackIconButton(),
        leadingWidth: 64,
      ),
      body: Column(
        children: [
          // ── Summary header ────────────────────────────
          Container(
            margin:  const EdgeInsets.fromLTRB(20, 8, 20, 0),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color:        AppColors.bgCard,
              borderRadius: BorderRadius.circular(16),
              border:       Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                _SummaryCount(
                  value: _classStudents.length,
                  label: 'Total',
                  color: AppColors.primary,
                ),
                const SizedBox(width: 12),
                _SummaryCount(
                  value: _presentCount,
                  label: 'Present',
                  color: AppColors.success,
                ),
                const SizedBox(width: 12),
                _SummaryCount(
                  value: _absentCount,
                  label: 'Absent',
                  color: AppColors.error,
                ),
                const Spacer(),
                // Mark all actions
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    GestureDetector(
                      onTap: () => _markAll(AttendanceStatus.present),
                      child: Text('All Present',
                        style: AppTextStyles.labelLarge.copyWith(
                          color: AppColors.success,
                        )),
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: () => _markAll(AttendanceStatus.absent),
                      child: Text('All Absent',
                        style: AppTextStyles.labelLarge.copyWith(
                          color: AppColors.error,
                        )),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── Date label ────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_rounded,
                  size: 14, color: AppColors.textHint),
                const SizedBox(width: 6),
                Text(_todayLabel,
                  style: AppTextStyles.bodyMedium),
                const Spacer(),
                Text('Tap to change status',
                  style: AppTextStyles.labelSmall),
              ],
            ),
          ),

          // ── Student list ──────────────────────────────
          Expanded(
            child: ListView.builder(
              padding:     const EdgeInsets.fromLTRB(20, 4, 20, 100),
              itemCount:   _classStudents.length,
              itemBuilder: (_, i) {
                final record = _classStudents[i];
                final status = _statusMap[record.studentId]!;
                return _ManualMarkTile(
                  record:   record,
                  status:   status,
                  onStatusChanged: (s) =>
                      setState(() => _statusMap[record.studentId] = s),
                );
              },
            ),
          ),
        ],
      ),

      // ── Submit FAB ────────────────────────────────────
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(
          20, 12, 20,
          MediaQuery.of(context).padding.bottom + 12,
        ),
        decoration: BoxDecoration(
          color:  AppColors.bgCard,
          border: Border(
            top: BorderSide(color: AppColors.border),
          ),
        ),
        child: PrimaryButton(
          label:     'Save Attendance',
          icon:      Icons.save_rounded,
          isLoading: _isSubmitting,
          onPressed: _submit,
        ),
      ),
    );
  }

  String get _todayLabel {
    final now = DateTime.now();
    const months = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec',
    ];
    const days = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
    return '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]} ${now.year}';
  }
}

// ─────────────────────────────────────────────────────────
//  Summary count badge
// ─────────────────────────────────────────────────────────
class _SummaryCount extends StatelessWidget {
  final int    value;
  final String label;
  final Color  color;

  const _SummaryCount({
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('$value',
          style: AppTextStyles.headlineMedium.copyWith(
            color: color, fontSize: 22,
          )),
        Text(label,
          style: AppTextStyles.labelSmall.copyWith(color: color)),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────
//  Manual mark tile — tap cycles through statuses
// ─────────────────────────────────────────────────────────
class _ManualMarkTile extends StatelessWidget {
  final AttendanceRecord   record;
  final AttendanceStatus   status;
  final ValueChanged<AttendanceStatus> onStatusChanged;

  const _ManualMarkTile({
    required this.record,
    required this.status,
    required this.onStatusChanged,
  });

  static const _cycle = [
    AttendanceStatus.present,
    AttendanceStatus.absent,
    AttendanceStatus.late,
    AttendanceStatus.excused,
  ];

  void _cycleStatus() {
    final idx  = _cycle.indexOf(status);
    final next = _cycle[(idx + 1) % _cycle.length];
    onStatusChanged(next);
  }

  String _initials(String name) => name
      .trim()
      .split(' ')
      .where((w) => w.isNotEmpty)
      .map((w) => w[0])
      .take(2)
      .join()
      .toUpperCase();

  @override
  Widget build(BuildContext context) {
    final color = status.color;

    return GestureDetector(
      onTap: _cycleStatus,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin:  const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color:        status == AttendanceStatus.present
                          ? AppColors.success.withOpacity(0.05)
                          : status == AttendanceStatus.absent
                              ? AppColors.error.withOpacity(0.05)
                              : AppColors.bgCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: status == AttendanceStatus.absent
                ? AppColors.error.withOpacity(0.25)
                : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            // Avatar
            Container(
              width:  44, height: 44,
              decoration: BoxDecoration(
                color:        color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Center(
                child: Text(_initials(record.studentName),
                  style: AppTextStyles.titleMedium.copyWith(
                    color: color, fontWeight: FontWeight.w800,
                  )),
              ),
            ),
            const SizedBox(width: 12),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(record.studentName,
                    style: AppTextStyles.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                    )),
                  Text(
                    '${record.rollNumber} · ${record.className}',
                    style: AppTextStyles.bodyMedium.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),

            // Status badge (tap to cycle)
            Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color:        color.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(100),
                    border:       Border.all(color: color.withOpacity(0.4)),
                  ),
                  child: Text(status.label,
                    style: AppTextStyles.labelLarge.copyWith(
                      color:      color,
                      fontWeight: FontWeight.w700,
                    )),
                ),
                const SizedBox(height: 4),
                Text('tap to change',
                  style: AppTextStyles.labelSmall.copyWith(fontSize: 9)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
