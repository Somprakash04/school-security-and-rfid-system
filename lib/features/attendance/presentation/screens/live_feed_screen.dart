// lib/features/attendance/presentation/screens/live_feed_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/attendance_bloc.dart';
import '../widgets/attendance_widgets.dart';
import '../../domain/attendance_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/shared_widgets.dart';

class LiveFeedScreen extends StatefulWidget {
  const LiveFeedScreen({super.key});

  @override
  State<LiveFeedScreen> createState() => _LiveFeedScreenState();
}

class _LiveFeedScreenState extends State<LiveFeedScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  // track which scan ids are "new" for animation
  final Set<String> _newScanIds = {};

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    context.read<AttendanceBloc>().add(InitAttendance());
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AttendanceBloc, AttendanceState>(
      listener: (context, state) {
        if (state is AttendanceLoaded && state.liveFeed.isNotEmpty) {
          final latest = state.liveFeed.first;
          setState(() => _newScanIds.add(latest.id));
          // Remove "new" flag after animation completes
          Future.delayed(
            const Duration(milliseconds: 600),
            () => mounted ? setState(() => _newScanIds.remove(latest.id)) : null,
          );
        }
        if (state is ManualMarkSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:         Text(state.message),
              backgroundColor: AppColors.success,
              behavior:        SnackBarBehavior.floating,
            ),
          );
        }
        if (state is AttendanceExported) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:         Text('Exported to ${state.filePath}'),
              backgroundColor: AppColors.info,
              behavior:        SnackBarBehavior.floating,
              action: SnackBarAction(
                label:     'Open',
                textColor: AppColors.bgDark,
                onPressed: () {},
              ),
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.bgDeep,
          body: SafeArea(
            child: Column(
              children: [

                // ── Header ────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Attendance',
                            style: AppTextStyles.displayMedium),
                          Text(_todayLabel,
                            style: AppTextStyles.bodyMedium),
                        ],
                      ),
                      const Spacer(),
                      if (state is AttendanceLoaded)
                        WSConnectionBadge(status: state.wsStatus),
                    ],
                  ),
                ),

                // ── Live stat strip ────────────────────────
                if (state is AttendanceLoaded) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: LiveStatStrip(stats: state.liveStats),
                  ),
                ],

                // ── Tab bar ────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Container(
                    decoration: BoxDecoration(
                      color:        AppColors.bgCard,
                      borderRadius: BorderRadius.circular(12),
                      border:       Border.all(color: AppColors.border),
                    ),
                    child: TabBar(
                      controller:        _tabCtrl,
                      labelColor:        AppColors.primary,
                      unselectedLabelColor: AppColors.textHint,
                      indicatorSize:     TabBarIndicatorSize.tab,
                      indicator: BoxDecoration(
                        color:        AppColors.primary.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.primary.withOpacity(0.4),
                        ),
                      ),
                      dividerColor:  Colors.transparent,
                      labelStyle:    AppTextStyles.labelLarge.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      unselectedLabelStyle: AppTextStyles.labelLarge,
                      tabs: const [
                        Tab(text: '  Live Feed  '),
                        Tab(text: '  Daily Log  '),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),

                // ── Tab content ────────────────────────────
                Expanded(
                  child: state is AttendanceLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        )
                      : state is AttendanceLoaded
                          ? TabBarView(
                              controller: _tabCtrl,
                              children: [
                                _LiveFeedTab(
                                  state:     state,
                                  newScanIds: _newScanIds,
                                ),
                                _DailyLogTab(state: state),
                              ],
                            )
                          : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String get _todayLabel {
    final now = DateTime.now();
    const months = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec',
    ];
    const days = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
    return '${days[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';
  }
}

// ─────────────────────────────────────────────────────────
//  Tab 1 — Live Feed
// ─────────────────────────────────────────────────────────
class _LiveFeedTab extends StatelessWidget {
  final AttendanceLoaded state;
  final Set<String>      newScanIds;

  const _LiveFeedTab({required this.state, required this.newScanIds});

  @override
  Widget build(BuildContext context) {
    if (state.liveFeed.isEmpty) {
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
              child: const Icon(Icons.wifi_tethering_rounded,
                size: 32, color: AppColors.textHint),
            ),
            const SizedBox(height: 16),
            Text('Waiting for scans…', style: AppTextStyles.headlineMedium),
            const SizedBox(height: 8),
            Text('RFID scans will appear here in real-time',
              style: AppTextStyles.bodyMedium),
          ],
        ),
      );
    }

    return ListView.builder(
      padding:     const EdgeInsets.fromLTRB(20, 12, 20, 100),
      itemCount:   state.liveFeed.length,
      itemBuilder: (_, i) {
        final scan = state.liveFeed[i];
        return LiveScanTile(
          scan:  scan,
          isNew: newScanIds.contains(scan.id),
          onTap: scan.isUnknown
              ? () => _showUnknownScanDialog(context, scan)
              : null,
        );
      },
    );
  }

  void _showUnknownScanDialog(BuildContext context, ScanEvent scan) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: AppColors.error.withOpacity(0.3)),
        ),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded,
              color: AppColors.error, size: 22),
            const SizedBox(width: 10),
            Text('Unknown Card', style: AppTextStyles.titleLarge.copyWith(
              color: AppColors.error,
            )),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('An unregistered RFID card was scanned.',
              style: AppTextStyles.bodyMedium),
            const SizedBox(height: 12),
            _DialogInfoRow(label: 'Card UID', value: scan.cardUid),
            _DialogInfoRow(label: 'Gate',     value: scan.gateName),
            _DialogInfoRow(label: 'Time',     value: scan.timeLabel),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Dismiss',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecond,
              )),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: context.push('/admin/rfid/register', extra: scan.cardUid);
            },
            child: Text('Register Card',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.primary, fontWeight: FontWeight.w700,
              )),
          ),
        ],
      ),
    );
  }
}

class _DialogInfoRow extends StatelessWidget {
  final String label, value;
  const _DialogInfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: Text(label, style: AppTextStyles.bodyMedium),
          ),
          Text(value,
            style: AppTextStyles.bodyMedium.copyWith(
              color:      AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontFamily: 'monospace',
            )),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
//  Tab 2 — Daily Log
// ─────────────────────────────────────────────────────────
class _DailyLogTab extends StatelessWidget {
  final AttendanceLoaded state;
  const _DailyLogTab({required this.state});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ── Toolbar: date picker + filter + export ──────
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          child: Row(
            children: [
              // Date picker button
              _DatePickerButton(
                date:     state.selectedDate,
                onPicked: (d) => context
                    .read<AttendanceBloc>()
                    .add(ChangeDailyLogDate(d)),
              ),
              const Spacer(),
              // Export button
              GestureDetector(
                onTap: () => context.read<AttendanceBloc>().add(
                  ExportAttendance(
                    from: state.selectedDate,
                    to:   state.selectedDate,
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color:        AppColors.bgCard,
                    borderRadius: BorderRadius.circular(10),
                    border:       Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      state.isExporting
                          ? const SizedBox(
                              width:  14, height: 14,
                              child:  CircularProgressIndicator(
                                strokeWidth: 2,
                                color:       AppColors.primary,
                              ),
                            )
                          : const Icon(Icons.download_rounded,
                              size: 16, color: AppColors.textSecond),
                      const SizedBox(width: 6),
                      Text('Export',
                        style: AppTextStyles.labelLarge.copyWith(
                          color: AppColors.textSecond,
                        )),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // ── Status filter tabs ─────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
          child: AttendanceFilterTabs(
            selected:  state.filterStatus,
            onChanged: (s) => s == null
                ? context.read<AttendanceBloc>().add(ClearAttendanceFilter())
                : context.read<AttendanceBloc>().add(
                    FilterDailyLog(status: s),
                  ),
          ),
        ),

        // ── Count row ──────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Row(
            children: [
              Text(
                '${state.filteredRecords.length} students',
                style: AppTextStyles.bodyMedium,
              ),
              const Spacer(),
              if (state.filterStatus != null)
                GestureDetector(
                  onTap: () => context
                      .read<AttendanceBloc>()
                      .add(ClearAttendanceFilter()),
                  child: Text('Clear filter',
                    style: AppTextStyles.labelLarge.copyWith(
                      color: AppColors.primary,
                    )),
                ),
            ],
          ),
        ),

        // ── Log list ────────────────────────────────────
        Expanded(
          child: state.filteredRecords.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.event_busy_rounded,
                        size: 48, color: AppColors.textHint),
                      const SizedBox(height: 12),
                      Text('No records found',
                        style: AppTextStyles.headlineMedium),
                    ],
                  ),
                )
              : ListView.builder(
                  padding:     const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  itemCount:   state.filteredRecords.length,
                  itemBuilder: (_, i) {
                    final rec = state.filteredRecords[i];
                    return AttendanceLogTile(
                      record:    rec,
                      onMarkTap: () => _showMarkSheet(context, rec),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _showMarkSheet(BuildContext context, AttendanceRecord record) {
    showModalBottomSheet(
      context:            context,
      backgroundColor:    AppColors.bgCard,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => BlocProvider.value(
        value: context.read<AttendanceBloc>(),
        child: MarkManualSheet(
          record:    record,
          onConfirm: (status, note) {
            context.read<AttendanceBloc>().add(
              MarkManualAttendance(
                studentId: record.studentId,
                status:    status,
                note:      note,
              ),
            );
          },
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
//  Date picker button
// ─────────────────────────────────────────────────────────
class _DatePickerButton extends StatelessWidget {
  final DateTime                  date;
  final void Function(DateTime)   onPicked;

  const _DatePickerButton({required this.date, required this.onPicked});

  String get _label {
    final now = DateTime.now();
    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return 'Today';
    }
    final yesterday = now.subtract(const Duration(days: 1));
    if (date.year == yesterday.year &&
        date.month == yesterday.month &&
        date.day == yesterday.day) {
      return 'Yesterday';
    }
    const months = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec',
    ];
    return '${date.day} ${months[date.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context:     context,
          initialDate: date,
          firstDate:   DateTime(2020),
          lastDate:    DateTime.now(),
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
        if (picked != null) onPicked(picked);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color:        AppColors.bgCard,
          borderRadius: BorderRadius.circular(10),
          border:       Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.calendar_today_rounded,
              size: 15, color: AppColors.textSecond),
            const SizedBox(width: 7),
            Text(_label,
              style: AppTextStyles.labelLarge.copyWith(
                color: AppColors.textSecond,
              )),
            const SizedBox(width: 5),
            const Icon(Icons.expand_more_rounded,
              size: 16, color: AppColors.textHint),
          ],
        ),
      ),
    );
  }
}
