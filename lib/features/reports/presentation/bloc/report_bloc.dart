// lib/features/reports/presentation/bloc/report_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/report_model.dart';

abstract class ReportEvent {}
class LoadReports   extends ReportEvent {}
class ExportReport  extends ReportEvent { final String format; ExportReport(this.format); }
class ChangeMonth   extends ReportEvent { final DateTime month; ChangeMonth(this.month); }

abstract class ReportState {}
class ReportInitial  extends ReportState {}
class ReportLoading  extends ReportState {}
class ReportExporting extends ReportState {}

class ReportLoaded extends ReportState {
  final MonthlyReport     monthly;
  final List<ClassReport> classReports;
  final DateTime          selectedMonth;

  ReportLoaded({
    required this.monthly,
    required this.classReports,
    required this.selectedMonth,
  });

  ReportLoaded copyWith({
    MonthlyReport?     monthly,
    List<ClassReport>? classReports,
    DateTime?          selectedMonth,
  }) => ReportLoaded(
    monthly:       monthly       ?? this.monthly,
    classReports:  classReports  ?? this.classReports,
    selectedMonth: selectedMonth ?? this.selectedMonth,
  );
}

class ReportExported extends ReportState { final String path; ReportExported(this.path); }
class ReportError    extends ReportState { final String message; ReportError(this.message); }

class ReportBloc extends Bloc<ReportEvent, ReportState> {
  ReportBloc() : super(ReportInitial()) {
    on<LoadReports> (_onLoad);
    on<ExportReport>(_onExport);
    on<ChangeMonth> (_onChangeMonth);
  }

  Future<void> _onLoad(LoadReports e, Emitter<ReportState> emit) async {
    emit(ReportLoading());
    await Future.delayed(const Duration(milliseconds: 700));
    emit(ReportLoaded(
      monthly:       MonthlyReport.mock,
      classReports:  ClassReport.mockList,
      selectedMonth: DateTime.now(),
    ));
  }

  Future<void> _onExport(ExportReport e, Emitter<ReportState> emit) async {
    if (state is! ReportLoaded) return;
    final cur = state as ReportLoaded;
    emit(ReportExporting());
    await Future.delayed(const Duration(seconds: 1));
    emit(ReportExported('/storage/Downloads/report.${e.format}'));
    emit(cur);
  }

  Future<void> _onChangeMonth(ChangeMonth e, Emitter<ReportState> emit) async {
    if (state is! ReportLoaded) return;
    emit(ReportLoading());
    await Future.delayed(const Duration(milliseconds: 500));
    emit((state as ReportLoaded).copyWith(selectedMonth: e.month));
  }
}
