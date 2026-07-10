// lib/features/dashboard/presentation/bloc/dashboard_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_rfid_system/features/dashboard/domain/dashboard_model.dart';

// ─────────────────────────────────────────────────────────
//  Events
// ─────────────────────────────────────────────────────────
abstract class DashboardEvent {}

class LoadDashboard        extends DashboardEvent {}
class RefreshDashboard     extends DashboardEvent {}
class NewScanReceived      extends DashboardEvent {
  final RecentScan scan;
  NewScanReceived(this.scan);
}
class DashboardDateChanged extends DashboardEvent {
  final DateTime date;
  DashboardDateChanged(this.date);
}

// ─────────────────────────────────────────────────────────
//  States
// ─────────────────────────────────────────────────────────
abstract class DashboardState {}

class DashboardInitial  extends DashboardState {}
class DashboardLoading  extends DashboardState {}

class DashboardLoaded extends DashboardState {
  final DashboardStats          stats;
  final List<WeeklyAttendance>  weeklyData;
  final List<RecentScan>        recentScans;
  final DateTime                selectedDate;
  final bool                    isRefreshing;

  DashboardLoaded({
    required this.stats,
    required this.weeklyData,
    required this.recentScans,
    required this.selectedDate,
    this.isRefreshing = false,
  });

  DashboardLoaded copyWith({
    DashboardStats?         stats,
    List<WeeklyAttendance>? weeklyData,
    List<RecentScan>?       recentScans,
    DateTime?               selectedDate,
    bool?                   isRefreshing,
  }) {
    return DashboardLoaded(
      stats:        stats        ?? this.stats,
      weeklyData:   weeklyData   ?? this.weeklyData,
      recentScans:  recentScans  ?? this.recentScans,
      selectedDate: selectedDate ?? this.selectedDate,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }
}

class DashboardError extends DashboardState {
  final String message;
  DashboardError(this.message);
}

// ─────────────────────────────────────────────────────────
//  BLoC
// ─────────────────────────────────────────────────────────
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc() : super(DashboardInitial()) {
    on<LoadDashboard>       (_onLoad);
    on<RefreshDashboard>    (_onRefresh);
    on<NewScanReceived>     (_onNewScan);
    on<DashboardDateChanged>(_onDateChanged);
  }

  Future<void> _onLoad(
    LoadDashboard event,
    Emitter<DashboardState> emit,
  ) async {
    emit(DashboardLoading());
    await Future.delayed(const Duration(milliseconds: 800)); // simulate API
    emit(DashboardLoaded(
      stats:        DashboardStats.mock,
      weeklyData:   WeeklyAttendance.mockWeek,
      recentScans:  RecentScan.mockList,
      selectedDate: DateTime.now(),
    ));
  }

  Future<void> _onRefresh(
    RefreshDashboard event,
    Emitter<DashboardState> emit,
  ) async {
    if (state is! DashboardLoaded) return;
    final current = state as DashboardLoaded;
    emit(current.copyWith(isRefreshing: true));
    await Future.delayed(const Duration(milliseconds: 800));
    emit(current.copyWith(
      stats:       DashboardStats.mock,
      isRefreshing: false,
    ));
  }

  Future<void> _onNewScan(
    NewScanReceived event,
    Emitter<DashboardState> emit,
  ) async {
    if (state is! DashboardLoaded) return;
    final current = state as DashboardLoaded;
    // Prepend new scan to the top of the list
    final updated = [event.scan, ...current.recentScans].take(20).toList();
    emit(current.copyWith(recentScans: updated));
  }

  Future<void> _onDateChanged(
    DashboardDateChanged event,
    Emitter<DashboardState> emit,
  ) async {
    if (state is! DashboardLoaded) return;
    final current = state as DashboardLoaded;
    emit(current.copyWith(isRefreshing: true, selectedDate: event.date));
    await Future.delayed(const Duration(milliseconds: 600));
    emit(current.copyWith(isRefreshing: false));
  }
}

