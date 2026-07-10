// lib/features/reports/domain/report_model.dart

class MonthlyReport {
  final String month;   // "June 2025"
  final int    totalDays;
  final int    totalStudents;
  final double avgAttendanceRate;
  final int    perfectAttendance;  // students with 100%
  final int    belowThreshold;     // students below 75%
  final List<DailyPoint> dailyPoints;

  const MonthlyReport({
    required this.month,
    required this.totalDays,
    required this.totalStudents,
    required this.avgAttendanceRate,
    required this.perfectAttendance,
    required this.belowThreshold,
    required this.dailyPoints,
  });

  static MonthlyReport get mock => MonthlyReport(
    month:              'June 2025',
    totalDays:          20,
    totalStudents:      480,
    avgAttendanceRate:  0.878,
    perfectAttendance:  112,
    belowThreshold:     38,
    dailyPoints: List.generate(20, (i) => DailyPoint(
      day:     i + 1,
      present: 380 + (i % 5) * 12,
      absent:  100 - (i % 5) * 12,
    )),
  );
}

class DailyPoint {
  final int day, present, absent;
  const DailyPoint({required this.day, required this.present, required this.absent});
}

class ClassReport {
  final String className;
  final int    total;
  final double attendanceRate;
  final int    present;

  const ClassReport({
    required this.className,
    required this.total,
    required this.attendanceRate,
    required this.present,
  });

  static List<ClassReport> get mockList => const [
    ClassReport(className: 'Class 10-A', total: 40, attendanceRate: 0.95, present: 38),
    ClassReport(className: 'Class 9-B',  total: 38, attendanceRate: 0.91, present: 35),
    ClassReport(className: 'Class 8-B',  total: 36, attendanceRate: 0.88, present: 32),
    ClassReport(className: 'Class 7-C',  total: 42, attendanceRate: 0.81, present: 34),
    ClassReport(className: 'Class 6-A',  total: 38, attendanceRate: 0.76, present: 29),
    ClassReport(className: 'Class 5-B',  total: 35, attendanceRate: 0.94, present: 33),
  ];
}
