// lib/app.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:go_router/go_router.dart';
import 'package:school_rfid_system/core/constants/app_constants.dart';

import 'package:school_rfid_system/core/di/injection.dart';
import 'package:school_rfid_system/core/router/app_router.dart';
import 'package:school_rfid_system/core/theme/app_theme.dart';

import 'package:school_rfid_system/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_rfid_system/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:school_rfid_system/features/students/presentation/bloc/student_bloc.dart';
import 'package:school_rfid_system/features/attendance/presentation/bloc/attendance_bloc.dart';
import 'package:school_rfid_system/features/notifications/presentation/bloc/notification_bloc.dart';
import 'package:school_rfid_system/features/reports/presentation/bloc/report_bloc.dart';

class EduGuardApp extends StatefulWidget {
  const EduGuardApp({super.key});

  @override
  State<EduGuardApp> createState() => _EduGuardAppState();
}

class _EduGuardAppState extends State<EduGuardApp> {
  late final AuthBloc    _authBloc;
  late final GoRouter    _router;

  @override
  void initState() {
    super.initState();
    _authBloc = getIt<AuthBloc>();
    _router   = AppRouter.createRouter(_authBloc);

    // Kick off auth check immediately so the router redirect fires
    // after the splash animation (SplashScreen also dispatches this,
    // but we do it here to ensure the stream emits before the first
    // GoRouter redirect evaluation).
    _authBloc.add(CheckAuthStatus());
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: _authBloc),
        BlocProvider<DashboardBloc>(   create: (_) => getIt<DashboardBloc>()),
        BlocProvider<StudentBloc>(     create: (_) => getIt<StudentBloc>()),
        BlocProvider<AttendanceBloc>(  create: (_) => getIt<AttendanceBloc>()),
        BlocProvider<NotificationBloc>(create: (_) => getIt<NotificationBloc>()),
        BlocProvider<ReportBloc>(      create: (_) => getIt<ReportBloc>()),
      ],
      child: MaterialApp.router(
        title:                    AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme:                    AppTheme.dark,
        darkTheme:                AppTheme.dark,
        themeMode:                ThemeMode.dark,
        routerConfig:             _router,
      ),
    );
  }
}
