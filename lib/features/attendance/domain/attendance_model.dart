// lib/features/attendance/domain/attendance_model.dart

import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────
//  Enums
// ─────────────────────────────────────────────────────────
enum ScanType        { entry, exit, unknown }
enum AttendanceStatus{ present, absent, late, excused, holiday }
enum ManualReason    { sick, leave, family, other }

extension ScanTypeExt on ScanType {
  String get label {
    switch (this) {
      case ScanType.entry:   return 'Entry';
      case ScanType.exit:    return 'Exit';
      case ScanType.unknown: return 'Unknown';
    }
  }
  IconData get icon {
    switch (this) {
      case ScanType.entry:   return Icons.login_rounded;
      case ScanType.exit:    return Icons.logout_rounded;
      case ScanType.unknown: return Icons.warning_amber_rounded;
    }
  }
  Color get color {
    switch (this) {
      case ScanType.entry:   return const Color(0xFF00D4AA);
      case ScanType.exit:    return const Color(0xFFF5A623);
      case ScanType.unknown: return const Color(0xFFFF4757);
    }
  }
}

extension AttendanceStatusExt on AttendanceStatus {
  String get label {
    switch (this) {
      case AttendanceStatus.present: return 'Present';
      case AttendanceStatus.absent:  return 'Absent';
      case AttendanceStatus.late:    return 'Late';
      case AttendanceStatus.excused: return 'Excused';
      case AttendanceStatus.holiday: return 'Holiday';
    }
  }
  Color get color {
    switch (this) {
      case AttendanceStatus.present: return const Color(0xFF00D4AA);
      case AttendanceStatus.absent:  return const Color(0xFFFF4757);
      case AttendanceStatus.late:    return const Color(0xFFF5A623);
      case AttendanceStatus.excused: return const Color(0xFF378ADD);
      case AttendanceStatus.holiday: return const Color(0xFF7F77DD);
    }
  }
}

// ─────────────────────────────────────────────────────────
//  Live scan event (from WebSocket / ESP32)
// ─────────────────────────────────────────────────────────
class ScanEvent {
  final String   id;           // unique event id
  final String   cardUid;      // raw RFID UID
  final ScanType scanType;
  final DateTime scannedAt;
  final String   gateName;     // "Main Gate", "Side Gate"
  final int?     deviceId;     // ESP32 device id

  // Student info (null if card is unknown)
  final int?    studentId;
  final String? studentName;
  final String? rollNumber;
  final String? className;

  bool get isUnknown => studentId == null;

  const ScanEvent({
    required this.id,
    required this.cardUid,
    required this.scanType,
    required this.scannedAt,
    required this.gateName,
    this.deviceId,
    this.studentId,
    this.studentName,
    this.rollNumber,
    this.className,
  });

  factory ScanEvent.fromJson(Map<String, dynamic> j) => ScanEvent(
    id:          j['id']          as String,
    cardUid:     j['card_uid']    as String,
    scanType:    ScanType.values.firstWhere((t) => t.name == j['scan_type']),
    scannedAt:   DateTime.parse(j['scanned_at'] as String),
    gateName:    j['gate_name']   as String,
    deviceId:    j['device_id']   as int?,
    studentId:   j['student_id']  as int?,
    studentName: j['student_name']as String?,
    rollNumber:  j['roll_number'] as String?,
    className:   j['class_name']  as String?,
  );

  String get timeLabel {
    final h = scannedAt.hour.toString().padLeft(2, '0');
    final m = scannedAt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String get timeAgo {
    final diff = DateTime.now().difference(scannedAt);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    return '${diff.inHours}h ago';
  }

  // ── Mock data ─────────────────────────────────────────
  static List<ScanEvent> get mockLiveFeed => [
    ScanEvent(
      id: '1', cardUid: 'A3F9B244',
      scanType: ScanType.entry,
      scannedAt: DateTime.now().subtract(const Duration(seconds: 20)),
      gateName: 'Main Gate', deviceId: 1,
      studentId: 1, studentName: 'Aisha Khan',
      rollNumber: '2024-081', className: 'Class 8-B',
    ),
    ScanEvent(
      id: '2', cardUid: 'B4C1D355',
      scanType: ScanType.entry,
      scannedAt: DateTime.now().subtract(const Duration(minutes: 2)),
      gateName: 'Main Gate', deviceId: 1,
      studentId: 2, studentName: 'Bilal Ahmed',
      rollNumber: '2024-045', className: 'Class 6-A',
    ),
    ScanEvent(
      id: '3', cardUid: 'XX994422',
      scanType: ScanType.unknown,
      scannedAt: DateTime.now().subtract(const Duration(minutes: 5)),
      gateName: 'Side Gate', deviceId: 2,
    ),
    ScanEvent(
      id: '4', cardUid: 'D6E3F577',
      scanType: ScanType.entry,
      scannedAt: DateTime.now().subtract(const Duration(minutes: 9)),
      gateName: 'Main Gate', deviceId: 1,
      studentId: 5, studentName: 'Zara Hussain',
      rollNumber: '2024-033', className: 'Class 5-B',
    ),
    ScanEvent(
      id: '5', cardUid: 'C5D2E466',
      scanType: ScanType.exit,
      scannedAt: DateTime.now().subtract(const Duration(minutes: 14)),
      gateName: 'Main Gate', deviceId: 1,
      studentId: 4, studentName: 'Hassan Raza',
      rollNumber: '2024-067', className: 'Class 7-C',
    ),
    ScanEvent(
      id: '6', cardUid: 'A3F9B244',
      scanType: ScanType.entry,
      scannedAt: DateTime.now().subtract(const Duration(minutes: 20)),
      gateName: 'Main Gate', deviceId: 1,
      studentId: 3, studentName: 'Sara Malik',
      rollNumber: '2024-112', className: 'Class 10-A',
    ),
  ];
}

// ─────────────────────────────────────────────────────────
//  Daily attendance record per student
// ─────────────────────────────────────────────────────────
class AttendanceRecord {
  final int              id;
  final int              studentId;
  final String           studentName;
  final String           rollNumber;
  final String           className;
  final DateTime         date;
  final AttendanceStatus status;
  final String?          entryTime;
  final String?          exitTime;
  final String?          note;
  final bool             isManual;    // manually marked vs RFID

  const AttendanceRecord({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.rollNumber,
    required this.className,
    required this.date,
    required this.status,
    this.entryTime,
    this.exitTime,
    this.note,
    this.isManual = false,
  });

  factory AttendanceRecord.fromJson(Map<String, dynamic> j) => AttendanceRecord(
    id:          j['id']           as int,
    studentId:   j['student_id']   as int,
    studentName: j['student_name'] as String,
    rollNumber:  j['roll_number']  as String,
    className:   j['class_name']   as String,
    date:        DateTime.parse(j['date'] as String),
    status:      AttendanceStatus.values
                   .firstWhere((s) => s.name == j['status']),
    entryTime:   j['entry_time']   as String?,
    exitTime:    j['exit_time']    as String?,
    note:        j['note']         as String?,
    isManual:    j['is_manual']    as bool? ?? false,
  );

  static List<AttendanceRecord> get mockDailyLog => [
    AttendanceRecord(
      id: 1, studentId: 1, studentName: 'Aisha Khan',
      rollNumber: '2024-081', className: 'Class 8-B',
      date: DateTime.now(), status: AttendanceStatus.present,
      entryTime: '07:52', exitTime: null,
    ),
    AttendanceRecord(
      id: 2, studentId: 2, studentName: 'Bilal Ahmed',
      rollNumber: '2024-045', className: 'Class 6-A',
      date: DateTime.now(), status: AttendanceStatus.present,
      entryTime: '07:58', exitTime: null,
    ),
    AttendanceRecord(
      id: 3, studentId: 3, studentName: 'Sara Malik',
      rollNumber: '2024-112', className: 'Class 10-A',
      date: DateTime.now(), status: AttendanceStatus.late,
      entryTime: '08:22', exitTime: null,
    ),
    AttendanceRecord(
      id: 4, studentId: 4, studentName: 'Hassan Raza',
      rollNumber: '2024-067', className: 'Class 7-C',
      date: DateTime.now(), status: AttendanceStatus.absent,
    ),
    AttendanceRecord(
      id: 5, studentId: 5, studentName: 'Zara Hussain',
      rollNumber: '2024-033', className: 'Class 5-B',
      date: DateTime.now(), status: AttendanceStatus.present,
      entryTime: '07:45', exitTime: null,
    ),
  ];
}

// ─────────────────────────────────────────────────────────
//  Live feed stats snapshot
// ─────────────────────────────────────────────────────────
class LiveFeedStats {
  final int entriesCount;
  final int exitsCount;
  final int unknownCount;
  final int totalExpected;
  final bool isConnected;   // WebSocket connected

  const LiveFeedStats({
    required this.entriesCount,
    required this.exitsCount,
    required this.unknownCount,
    required this.totalExpected,
    required this.isConnected,
  });

  static const mock = LiveFeedStats(
    entriesCount:  412,
    exitsCount:    8,
    unknownCount:  2,
    totalExpected: 480,
    isConnected:   true,
  );
}
