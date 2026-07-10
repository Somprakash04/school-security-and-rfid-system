// lib/features/attendance/presentation/screens/attendance_log_screen.dart
//
// Full historical attendance log with:
//  - Date range picker
//  - Class / status filters
//  - Export to CSV / PDF
//  - Summary stats bar

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/attendance_bloc.dart';
import '../widgets/attendance_widgets.dart';
import '../../domain/attendance_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/shared_widgets.dart';

class AttendanceLogScreen extends StatefulWidget {
  const AttendanceLogScreen({super.key});

  @override
  State<AttendanceLogScreen> createState() => _AttendanceLogScreenState();
}

class _AttendanceLogScreenState extends State<AttendanceLogScreen> {
  DateTime _fromDate = DateTime.now().subtract(const Duration(days: 7));
  DateTime _toDate   = DateTime.now();

  @override
  void initState() {
    super.initState();
    context.read<AttendanceBloc>().add(InitAttendance());
  }

  Future<void> _pickDateRange() async {
    final range = await showDateRangePicker(
      context:    context,
      firstDate:  DateTime(2023),
      lastDate:   DateTime.now(),
      initialDateRange: DateTimeRange(start: _fromDate, end: _toDate),
      builder: (_, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary:   AppColors.primary,
            onPrimary: AppColors.bgDark,
            surface:   AppColors.bgCard,
            onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (range != null) {
      setState(() {
        _fromDate = range.start;
        _toDate   = range.end;
      });
    }
  }

  String _formatDate(DateTime dt) {
    const m = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec',
    ];
    return '${dt.day} ${m[dt.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AttendanceBloc, AttendanceState>(
      listener: (context, state) {
        if (state is AttendanceExported) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:         Text('Exported: ${state.filePath}'),
              backgroundColor: AppColors.info,
              behavior:        SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.bgDeep,
          appBar: AppBar(
            backgroundColor: AppColors.bgDeep,
            title: Text('Attendance Log', style: AppTextStyles.titleLarge),
            leading: const BackIconButton(),
            leadingWidth: 64,
            actions: [
              // Export button
              if (state is AttendanceLoaded)
                GestureDetector(
                  onTap: () => context.read<AttendanceBloc>().add(
                    ExportAttendance(from: _fromDate, to: _toDate),
                  ),
                  child: Container(
                    margin:  const EdgeInsets.only(right: 16),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color:        AppColors.primary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                      border:       Border.all(
                        color: AppColors.primary.withOpacity(0.35),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        state.isExporting
                            ? const SizedBox(
                                width: 13, height: 13,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color:       AppColors.primary,
                                ),
                              )
                            : const Icon(Icons.ios_share_rounded,
                                size: 14, color: AppColors.primary),
                        const SizedBox(width: 5),
                        Text('Export',
                          style: AppTextStyles.labelLarge.copyWith(
                            color: AppColors.primary,
                          )),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          body: Column(
            children: [

              // ── Date range + filter bar ─────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Row(
                  children: [
                    // Date range button
                    GestureDetector(
                      onTap: _pickDateRange,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color:        AppColors.bgCard,
                          borderRadius: BorderRadius.circular(10),
                          border:       Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.date_range_rounded,
                              size: 15, color: AppColors.textSecond),
                            const SizedBox(width: 7),
                            Text(
                              '${_formatDate(_fromDate)} – ${_formatDate(_toDate)}',
                              style: AppTextStyles.labelLarge.copyWith(
                                color: AppColors.textSecond,
                              ),
                            ),
                            const SizedBox(width: 5),
                            const Icon(Icons.expand_more_rounded,
                              size: 16, color: AppColors.textHint),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Status filter tabs ──────────────────────
              if (state is AttendanceLoaded) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: AttendanceFilterTabs(
                    selected:  state.filterStatus,
                    onChanged: (s) => s == null
                        ? context.read<AttendanceBloc>().add(ClearAttendanceFilter())
                        : context.read<AttendanceBloc>().add(FilterDailyLog(status: s)),
                  ),
                ),

                // ── Summary stats strip ───────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                  child: _SummaryStatsStrip(records: state.filteredRecords),
                ),
              ],

              // ── List ────────────────────────────────────
              Expanded(
                child: state is AttendanceLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      )
                    : state is AttendanceLoaded
                        ? state.filteredRecords.isEmpty
                            ? _EmptyState()
                            : ListView.builder(
                                padding:     const EdgeInsets.fromLTRB(
                                  20, 4, 20, 100,
                                ),
                                itemCount:   state.filteredRecords.length,
                                itemBuilder: (_, i) => AttendanceLogTile(
                                  record:    state.filteredRecords[i],
                                  onMarkTap: null,
                                ),
                              )
                        : const SizedBox.shrink(),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────
//  Summary stats strip
// ─────────────────────────────────────────────────────────
class _SummaryStatsStrip extends StatelessWidget {
  final List<AttendanceRecord> records;
  const _SummaryStatsStrip({required this.records});

  int _count(AttendanceStatus s) =>
      records.where((r) => r.status == s).length;

  @override
  Widget build(BuildContext context) {
    final present = _count(AttendanceStatus.present);
    final absent  = _count(AttendanceStatus.absent);
    final late    = _count(AttendanceStatus.late);
    final excused = _count(AttendanceStatus.excused);
    final total   = records.length;
    final rate    = total == 0 ? 0.0 : present / total;

    return Container(
      padding:    const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color:        AppColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border:       Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _MiniStat(value: '$present', label: 'Present', color: AppColors.success),
              _VertDivider(),
              _MiniStat(value: '$absent',  label: 'Absent',  color: AppColors.error),
              _VertDivider(),
              _MiniStat(value: '$late',    label: 'Late',    color: AppColors.warning),
              _VertDivider(),
              _MiniStat(value: '$excused', label: 'Excused', color: AppColors.info),
              _VertDivider(),
              _MiniStat(
                value: '${(rate * 100).toStringAsFixed(0)}%',
                label: 'Rate',
                color: rate >= 0.85 ? AppColors.success : AppColors.warning,
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value:           rate,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation<Color>(
                rate >= 0.85 ? AppColors.success : AppColors.warning,
              ),
              minHeight: 5,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String value, label;
  final Color  color;
  const _MiniStat({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
          style: AppTextStyles.titleMedium.copyWith(
            color: color, fontWeight: FontWeight.w800,
          )),
        Text(label, style: AppTextStyles.labelSmall.copyWith(color: color)),
      ],
    );
  }
}

class _VertDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1, height: 32,
      color: AppColors.border,
    );
  }
}

// ─────────────────────────────────────────────────────────
//  Empty state
// ─────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width:  72, height: 72,
            decoration: BoxDecoration(
              color:        AppColors.bgCard,
              borderRadius: BorderRadius.circular(20),
              border:       Border.all(color: AppColors.border),
            ),
            child: const Icon(Icons.event_note_rounded,
              size: 32, color: AppColors.textHint),
          ),
          const SizedBox(height: 16),
          Text('No records found', style: AppTextStyles.headlineMedium),
          const SizedBox(height: 8),
          Text('Try a different date range or filter',
            style: AppTextStyles.bodyMedium),
        ],
      ),
    );
  }
}
