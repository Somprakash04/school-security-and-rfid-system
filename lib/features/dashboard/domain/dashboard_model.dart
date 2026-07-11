// lib/features/dashboard/domain/dashboard_model.dart

// ─────────────────────────────────────────────────────────
//  Dashboard Stats
// ─────────────────────────────────────────────────────────
import 'package:flutter/cupertino.dart';

class DashboardStats {
  final int    totalStudents;
  final int    presentToday;
  final int    absentToday;
  final int    lateToday;
  final double attendanceRate;   // 0.0 – 1.0
  final int    totalTeachers;
  final int    activeDevices;
  final int    unknownScansToday;

  const DashboardStats({
    required this.totalStudents,
    required this.presentToday,
    required this.absentToday,
    required this.lateToday,
    required this.attendanceRate,
    required this.totalTeachers,
    required this.activeDevices,
    required this.unknownScansToday,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> j) => DashboardStats(
    totalStudents:    j['total_students']     as int,
    presentToday:     j['present_today']      as int,
    absentToday:      j['absent_today']       as int,
    lateToday:        j['late_today']         as int,
    attendanceRate:   (j['attendance_rate']   as num).toDouble(),
    totalTeachers:    j['total_teachers']     as int,
    activeDevices:    j['active_devices']     as int,
    unknownScansToday:j['unknown_scans_today']as int,
  );

  // Mock data for UI development
  static DashboardStats get mock => const DashboardStats(
    totalStudents:     480,
    presentToday:      412,
    absentToday:       52,
    lateToday:         16,
    attendanceRate:    0.858,
    totalTeachers:     32,
    activeDevices:     4,
    unknownScansToday: 2,
  );
}

// ─────────────────────────────────────────────────────────
//  Weekly Attendance Chart Data
// ─────────────────────────────────────────────────────────
class WeeklyAttendance {
  final String day;          // Mon, Tue …
  final int    present;
  final int    absent;
  final int    late;

  const WeeklyAttendance({
    required this.day,
    required this.present,
    required this.absent,
    required this.late,
  });

  static List<WeeklyAttendance> get mockWeek => const [
    WeeklyAttendance(day: 'Mon', present: 420, absent: 48, late: 12),
    WeeklyAttendance(day: 'Tue', present: 435, absent: 35, late: 10),
    WeeklyAttendance(day: 'Wed', present: 410, absent: 55, late: 15),
    WeeklyAttendance(day: 'Thu', present: 442, absent: 28, late:  10),
    WeeklyAttendance(day: 'Fri', present: 412, absent: 52, late: 16),
  ];
}

// ─────────────────────────────────────────────────────────
//  Recent RFID Scan entry
// ─────────────────────────────────────────────────────────
enum ScanType { entry, exit, unknown }

class RecentScan {
  final int      id;
  final String   studentName;
  final String   rollNumber;
  final String   className;
  final String?  avatarUrl;
  final ScanType scanType;
  final DateTime scannedAt;
  final String   gate;          // e.g. "Main Gate"
  final bool     isUnknown;

  const RecentScan({
    required this.id,
    required this.studentName,
    required this.rollNumber,
    required this.className,
    this.avatarUrl,
    required this.scanType,
    required this.scannedAt,
    required this.gate,
    this.isUnknown = false,
  });

  static List<RecentScan> get mockList => [
    RecentScan(
      id: 1, studentName: 'Arun',
      rollNumber: '2024-081', className: 'CSE I-B',
      scanType: ScanType.entry,
      scannedAt: DateTime.now().subtract(const Duration(minutes: 3)),
      gate: 'Main Gate',
    ),
    RecentScan(
      id: 2, studentName: 'Dev',
      rollNumber: '2024-045', className: 'CSE II-A',
      scanType: ScanType.entry,
      scannedAt: DateTime.now().subtract(const Duration(minutes: 7)),
      gate: 'Main Gate',
    ),
    RecentScan(
      id: 3, studentName: 'Unknown Card',
      rollNumber: 'UID: A3F9B2',  className: '—',
      scanType: ScanType.unknown,
      scannedAt: DateTime.now().subtract(const Duration(minutes: 12)),
      gate: 'Side Gate',
      isUnknown: true,
    ),
    RecentScan(
      id: 4, studentName: 'Arun',
      rollNumber: '2024-112', className: 'CSE II-A',
      scanType: ScanType.exit,
      scannedAt: DateTime.now().subtract(const Duration(minutes: 18)),
      gate: 'Main Gate',
    ),
    RecentScan(
      id: 5, studentName: 'Karan',
      rollNumber: '2024-067', className: 'CSE III-C',
      scanType: ScanType.entry,
      scannedAt: DateTime.now().subtract(const Duration(minutes: 25)),
      gate: 'Main Gate',
    ),
  ];
}

// ─────────────────────────────────────────────────────────
//  Quick Action item
// ─────────────────────────────────────────────────────────

class QuickAction {
  final String   label;
  final IconData icon;
  final Color    color;
  final String   route;

  const QuickAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.route,
  });
}

class StatCardData {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final String? badge;

  const StatCardData({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.badge,
  });
}
