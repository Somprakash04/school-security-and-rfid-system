// lib/core/constants/app_constants.dart

class AppConstants {
  AppConstants._();

  static const String appName       = 'EduGuard';
  static const String appTagline    = 'School Security & Attendance';
  static const int    otpLength     = 6;
  static const int    otpExpirySecs = 300; // 5 min
  static const int    maxScanFeed   = 50;
  static const String dateFormat    = 'dd MMM yyyy';
  static const String timeFormat    = 'HH:mm';
}

class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'http://192.168.1.100:3000/api';
  static const String wsUrl   = 'ws://192.168.1.100:3000';

  // Auth
  static const String login         = '/auth/login';
  static const String logout        = '/auth/logout';
  static const String refreshToken  = '/auth/refresh';
  static const String sendOtp       = '/auth/send-otp';
  static const String verifyOtp     = '/auth/verify-otp';
  static const String resetPassword = '/auth/reset-password';
  static const String me            = '/auth/me';

  // Students
  static const String students      = '/students';
  static String student(int id)     => '/students/$id';
  static String assignRfid(int id)  => '/students/$id/rfid';

  // Attendance
  static const String attendance        = '/attendance';
  static const String attendanceToday   = '/attendance/today';
  static const String attendanceLiveFeed= '/attendance/live';
  static String studentAttendance(int id)=> '/attendance/student/$id';

  // RFID
  static const String rfidCards         = '/rfid-cards';
  static String rfidCard(int id)        => '/rfid-cards/$id';

  // Reports
  static const String reports           = '/reports';
  static const String reportExport      = '/reports/export';

  // Devices
  static const String devices           = '/devices';
  static String device(int id)          => '/devices/$id';

  // Notifications
  static const String notifications     = '/notifications';
  static String notification(int id)    => '/notifications/$id';
  static const String notifMarkAllRead  = '/notifications/read-all';

  // Dashboard
  static const String dashboardStats    = '/dashboard/stats';
  static const String weeklyAttendance  = '/dashboard/weekly';
}

class RouteNames {
  RouteNames._();

  static const String splash          = '/';
  static const String onboarding      = '/onboarding';
  static const String login           = '/auth/login';
  static const String forgotPassword  = '/auth/forgot';
  static const String otp             = '/auth/otp';
  static const String resetPassword   = '/auth/reset';

  // Admin
  static const String adminDashboard  = '/admin/dashboard';
  static const String adminStudents   = '/admin/students';
  static const String adminAddStudent = '/admin/students/add';
  static String adminEditStudent(int id) => '/admin/students/$id/edit';
  static String adminStudentProfile(int id) => '/admin/students/$id';
  static const String adminLiveFeed   = '/admin/live';
  static const String adminReports    = '/admin/reports';
  static const String adminDevices    = '/admin/devices';
  static const String adminSecurity   = '/admin/security';
  static const String adminRfid       = '/admin/rfid';

  // Teacher
  static const String teacherDashboard  = '/teacher/dashboard';
  static const String teacherAttendance = '/teacher/attendance';
  static const String teacherStudents   = '/teacher/students';

  // Parent
  static const String parentHome        = '/parent/home';
  static const String parentHistory     = '/parent/history';
  static const String parentAlerts      = '/parent/alerts';

  // Student
  static const String studentHome       = '/student/home';
  static const String studentAttendance = '/student/attendance';

  // Common
  static const String notifications     = '/notifications';
  static const String profile           = '/profile';
  static const String settings          = '/settings';
}
