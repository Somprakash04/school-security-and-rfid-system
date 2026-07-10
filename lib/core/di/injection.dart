// lib/core/di/injection.dart
//
// Simple service-locator setup using get_it.
// Run `setupDependencies()` once in main() before runApp().

import 'package:get_it/get_it.dart';
import 'package:school_rfid_system/core/network/dio_client.dart';

import 'package:school_rfid_system/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_rfid_system/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:school_rfid_system/features/students/presentation/bloc/student_bloc.dart';
import 'package:school_rfid_system/features/attendance/presentation/bloc/attendance_bloc.dart';
import 'package:school_rfid_system/features/notifications/presentation/bloc/notification_bloc.dart';
import 'package:school_rfid_system/features/reports/presentation/bloc/report_bloc.dart';

import 'package:school_rfid_system/services/websocket_service.dart';
import 'package:school_rfid_system/services/fcm_service.dart';

final getIt = GetIt.instance;

Future<void> setupDependencies() async {
  // ── Core services (singletons) ────────────────────────
  DioClient.instance.init();
  getIt.registerSingleton<DioClient>(DioClient.instance);

  getIt.registerSingleton<WebSocketService>(WebSocketService.instance);

  await FCMService.instance.init();
  getIt.registerSingleton<FCMService>(FCMService.instance);

  // ── BLoCs (factory = new instance per request) ────────
  // AuthBloc is a singleton because it drives router redirects
  getIt.registerLazySingleton<AuthBloc>(() => AuthBloc());

  getIt.registerFactory<DashboardBloc>(    () => DashboardBloc());
  getIt.registerFactory<StudentBloc>(      () => StudentBloc());
  getIt.registerFactory<AttendanceBloc>(   () => AttendanceBloc(
    wsService: getIt<WebSocketService>(),
  ));
  getIt.registerFactory<NotificationBloc>( () => NotificationBloc());
  getIt.registerFactory<ReportBloc>(       () => ReportBloc());
}
