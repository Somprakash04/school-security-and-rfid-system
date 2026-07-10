// lib/features/attendance/presentation/bloc/attendance_bloc.dart

import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_rfid_system/features/attendance/domain/attendance_model.dart';
import '../../../../services/websocket_service.dart';

// ─────────────────────────────────────────────────────────
//  Events
// ─────────────────────────────────────────────────────────
abstract class AttendanceEvent {}

class InitAttendance        extends AttendanceEvent {}
class LoadDailyLog          extends AttendanceEvent {
  final DateTime date;
  LoadDailyLog(this.date);
}
class LiveScanReceived       extends AttendanceEvent {
  final ScanEvent scan;
  LiveScanReceived(this.scan);
}
class WSStatusChanged        extends AttendanceEvent {
  final WSStatus status;
  WSStatusChanged(this.status);
}
class MarkManualAttendance   extends AttendanceEvent {
  final int              studentId;
  final AttendanceStatus status;
  final String?          note;
  MarkManualAttendance({
    required this.studentId,
    required this.status,
    this.note,
  });
}
class FilterDailyLog         extends AttendanceEvent {
  final AttendanceStatus? status;
  final String?           className;
  FilterDailyLog({this.status, this.className});
}
class ClearAttendanceFilter  extends AttendanceEvent {}
class ChangeDailyLogDate     extends AttendanceEvent {
  final DateTime date;
  ChangeDailyLogDate(this.date);
}
class ExportAttendance       extends AttendanceEvent {
  final DateTime from;
  final DateTime to;
  ExportAttendance({required this.from, required this.to});
}

// ─────────────────────────────────────────────────────────
//  States
// ─────────────────────────────────────────────────────────
abstract class AttendanceState {
  const AttendanceState();
}

class AttendanceInitial extends AttendanceState {}
class AttendanceLoading extends AttendanceState {}

class AttendanceLoaded extends AttendanceState {
  // Live feed
  final List<ScanEvent>        liveFeed;
  final LiveFeedStats          liveStats;
  final WSStatus               wsStatus;

  // Daily log
  final List<AttendanceRecord> allRecords;
  final List<AttendanceRecord> filteredRecords;
  final DateTime               selectedDate;
  final AttendanceStatus?      filterStatus;
  final String?                filterClass;

  // UI flags
  final bool isMarkingManual;
  final bool isExporting;

  const AttendanceLoaded({
    required this.liveFeed,
    required this.liveStats,
    required this.wsStatus,
    required this.allRecords,
    required this.filteredRecords,
    required this.selectedDate,
    this.filterStatus,
    this.filterClass,
    this.isMarkingManual = false,
    this.isExporting     = false,
  });

  AttendanceLoaded copyWith({
    List<ScanEvent>?        liveFeed,
    LiveFeedStats?          liveStats,
    WSStatus?               wsStatus,
    List<AttendanceRecord>? allRecords,
    List<AttendanceRecord>? filteredRecords,
    DateTime?               selectedDate,
    AttendanceStatus?       filterStatus,
    String?                 filterClass,
    bool?                   isMarkingManual,
    bool?                   isExporting,
    bool                    clearFilterStatus = false,
    bool                    clearFilterClass  = false,
  }) {
    return AttendanceLoaded(
      liveFeed:        liveFeed        ?? this.liveFeed,
      liveStats:       liveStats       ?? this.liveStats,
      wsStatus:        wsStatus        ?? this.wsStatus,
      allRecords:      allRecords      ?? this.allRecords,
      filteredRecords: filteredRecords ?? this.filteredRecords,
      selectedDate:    selectedDate    ?? this.selectedDate,
      filterStatus:    clearFilterStatus ? null : (filterStatus ?? this.filterStatus),
      filterClass:     clearFilterClass  ? null : (filterClass  ?? this.filterClass),
      isMarkingManual: isMarkingManual ?? this.isMarkingManual,
      isExporting:     isExporting     ?? this.isExporting,
    );
  }
}

class AttendanceError   extends AttendanceState {
  final String message;
  AttendanceError(this.message);
}
class AttendanceExported extends AttendanceState {
  final String filePath;
  AttendanceExported(this.filePath);
}
class ManualMarkSuccess extends AttendanceState {
  final String message;
  ManualMarkSuccess(this.message);
}

// ─────────────────────────────────────────────────────────
//  BLoC
// ─────────────────────────────────────────────────────────
class AttendanceBloc extends Bloc<AttendanceEvent, AttendanceState> {
  final WebSocketService _ws;
  StreamSubscription<ScanEvent>? _scanSub;
  StreamSubscription<WSStatus>?  _statusSub;

  AttendanceBloc({WebSocketService? wsService})
      : _ws = wsService ?? WebSocketService.instance,
        super(AttendanceInitial()) {
    on<InitAttendance>       (_onInit);
    on<LoadDailyLog>         (_onLoadDailyLog);
    on<LiveScanReceived>     (_onLiveScan);
    on<WSStatusChanged>      (_onWSStatus);
    on<MarkManualAttendance> (_onMarkManual);
    on<FilterDailyLog>       (_onFilter);
    on<ClearAttendanceFilter>(_onClearFilter);
    on<ChangeDailyLogDate>   (_onChangeDate);
    on<ExportAttendance>     (_onExport);
  }

  // ── Init: connect WS + load data ──────────────────────
  Future<void> _onInit(
    InitAttendance event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(AttendanceLoading());

    // Subscribe to WS streams
    _scanSub = _ws.scanStream.listen(
      (scan) => add(LiveScanReceived(scan)),
    );
    _statusSub = _ws.statusStream.listen(
      (s) => add(WSStatusChanged(s)),
    );

    // Connect WebSocket (mock or real)
    await _ws.connect('ws://your-server-ip:3000');

    // Load today's attendance log
    await Future.delayed(const Duration(milliseconds: 600));

    final records = AttendanceRecord.mockDailyLog;
    emit(AttendanceLoaded(
      liveFeed:        ScanEvent.mockLiveFeed,
      liveStats:       LiveFeedStats.mock,
      wsStatus:        _ws.status,
      allRecords:      records,
      filteredRecords: records,
      selectedDate:    DateTime.now(),
    ));
  }

  // ── Load log for a date ───────────────────────────────
  Future<void> _onLoadDailyLog(
    LoadDailyLog event,
    Emitter<AttendanceState> emit,
  ) async {
    if (state is! AttendanceLoaded) return;
    final cur = state as AttendanceLoaded;
    emit(cur.copyWith(isMarkingManual: true));

    await Future.delayed(const Duration(milliseconds: 500));
    // TODO: final records = await _repo.getDailyLog(event.date);
    final records = AttendanceRecord.mockDailyLog;

    emit(cur.copyWith(
      allRecords:      records,
      filteredRecords: records,
      selectedDate:    event.date,
      isMarkingManual: false,
    ));
  }

  // ── New live scan from WS ─────────────────────────────
  Future<void> _onLiveScan(
    LiveScanReceived event,
    Emitter<AttendanceState> emit,
  ) async {
    if (state is! AttendanceLoaded) return;
    final cur  = state as AttendanceLoaded;

    // Prepend to live feed (keep max 50)
    final feed = [event.scan, ...cur.liveFeed].take(50).toList();

    // Update live stats
    final stats = LiveFeedStats(
      entriesCount:  event.scan.scanType == ScanType.entry
                       ? cur.liveStats.entriesCount + 1
                       : cur.liveStats.entriesCount,
      exitsCount:    event.scan.scanType == ScanType.exit
                       ? cur.liveStats.exitsCount + 1
                       : cur.liveStats.exitsCount,
      unknownCount:  event.scan.isUnknown
                       ? cur.liveStats.unknownCount + 1
                       : cur.liveStats.unknownCount,
      totalExpected: cur.liveStats.totalExpected,
      isConnected:   true,
    );

    emit(cur.copyWith(liveFeed: feed, liveStats: stats));
  }

  // ── WS connection status changed ──────────────────────
  Future<void> _onWSStatus(
    WSStatusChanged event,
    Emitter<AttendanceState> emit,
  ) async {
    if (state is! AttendanceLoaded) return;
    emit((state as AttendanceLoaded).copyWith(wsStatus: event.status));
  }

  // ── Mark manual attendance ────────────────────────────
  Future<void> _onMarkManual(
    MarkManualAttendance event,
    Emitter<AttendanceState> emit,
  ) async {
    if (state is! AttendanceLoaded) return;
    final cur = state as AttendanceLoaded;
    emit(cur.copyWith(isMarkingManual: true));

    await Future.delayed(const Duration(milliseconds: 700));
    // TODO: await _repo.markManual(studentId, status, note)

    // Update the record in local list
    final updated = cur.allRecords.map((r) {
      if (r.studentId == event.studentId) {
        return AttendanceRecord(
          id:          r.id,
          studentId:   r.studentId,
          studentName: r.studentName,
          rollNumber:  r.rollNumber,
          className:   r.className,
          date:        r.date,
          status:      event.status,
          entryTime:   r.entryTime,
          exitTime:    r.exitTime,
          note:        event.note,
          isManual:    true,
        );
      }
      return r;
    }).toList();

    emit(cur.copyWith(
      allRecords:      updated,
      filteredRecords: updated,
      isMarkingManual: false,
    ));
    emit(ManualMarkSuccess('Attendance marked successfully'));
  }

  // ── Filter daily log ──────────────────────────────────
  Future<void> _onFilter(
    FilterDailyLog event,
    Emitter<AttendanceState> emit,
  ) async {
    if (state is! AttendanceLoaded) return;
    final cur      = state as AttendanceLoaded;
    final filtered = cur.allRecords.where((r) {
      if (event.status    != null && r.status    != event.status)    return false;
      if (event.className != null && r.className != event.className) return false;
      return true;
    }).toList();
    emit(cur.copyWith(
      filteredRecords: filtered,
      filterStatus:    event.status,
      filterClass:     event.className,
    ));
  }

  // ── Clear filter ──────────────────────────────────────
  Future<void> _onClearFilter(
    ClearAttendanceFilter event,
    Emitter<AttendanceState> emit,
  ) async {
    if (state is! AttendanceLoaded) return;
    final cur = state as AttendanceLoaded;
    emit(cur.copyWith(
      filteredRecords:   cur.allRecords,
      clearFilterStatus: true,
      clearFilterClass:  true,
    ));
  }

  // ── Change date ───────────────────────────────────────
  Future<void> _onChangeDate(
    ChangeDailyLogDate event,
    Emitter<AttendanceState> emit,
  ) async {
    add(LoadDailyLog(event.date));
  }

  // ── Export ────────────────────────────────────────────
  Future<void> _onExport(
    ExportAttendance event,
    Emitter<AttendanceState> emit,
  ) async {
    if (state is! AttendanceLoaded) return;
    final cur = state as AttendanceLoaded;
    emit(cur.copyWith(isExporting: true));

    await Future.delayed(const Duration(seconds: 1));
    // TODO: final path = await _exportService.exportCSV(records, from, to)

    emit(cur.copyWith(isExporting: false));
    emit(AttendanceExported('/storage/emulated/0/Downloads/attendance_export.csv'));
  }

  @override
  Future<void> close() {
    _scanSub?.cancel();
    _statusSub?.cancel();
    return super.close();
  }
}
