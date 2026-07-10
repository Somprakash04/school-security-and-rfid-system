// lib/features/students/presentation/bloc/student_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/student_model.dart';

// ─────────────────────────────────────────────────────────
//  Events
// ─────────────────────────────────────────────────────────
abstract class StudentEvent {}

class LoadStudents    extends StudentEvent {}
class SearchStudents  extends StudentEvent {
  final String query;
  SearchStudents(this.query);
}
class FilterStudents  extends StudentEvent {
  final StudentFilter filter;
  FilterStudents(this.filter);
}
class ClearFilter     extends StudentEvent {}
class DeleteStudent   extends StudentEvent {
  final int id;
  DeleteStudent(this.id);
}
class AddStudent extends StudentEvent {
  final StudentModel student;
  AddStudent(this.student);
}
class UpdateStudent extends StudentEvent {
  final StudentModel student;
  UpdateStudent(this.student);
}
class AssignRFIDCard extends StudentEvent {
  final int    studentId;
  final String uid;
  AssignRFIDCard({required this.studentId, required this.uid});
}
class UnassignRFIDCard extends StudentEvent {
  final int studentId;
  UnassignRFIDCard(this.studentId);
}

// ─────────────────────────────────────────────────────────
//  States
// ─────────────────────────────────────────────────────────
abstract class StudentState {}

class StudentInitial extends StudentState {}
class StudentLoading extends StudentState {}

class StudentLoaded extends StudentState {
  final List<StudentModel> allStudents;
  final List<StudentModel> filteredStudents;
  final StudentFilter      activeFilter;
  final bool               isSubmitting;   // add/edit/delete in progress

  StudentLoaded({
    required this.allStudents,
    required this.filteredStudents,
    required this.activeFilter,
    this.isSubmitting = false,
  });

  StudentLoaded copyWith({
    List<StudentModel>? allStudents,
    List<StudentModel>? filteredStudents,
    StudentFilter?      activeFilter,
    bool?               isSubmitting,
  }) {
    return StudentLoaded(
      allStudents:      allStudents      ?? this.allStudents,
      filteredStudents: filteredStudents ?? this.filteredStudents,
      activeFilter:     activeFilter     ?? this.activeFilter,
      isSubmitting:     isSubmitting     ?? this.isSubmitting,
    );
  }
}

class StudentError           extends StudentState { final String message; StudentError(this.message); }
class StudentActionSuccess   extends StudentState { final String message; StudentActionSuccess(this.message); }

// ─────────────────────────────────────────────────────────
//  BLoC
// ─────────────────────────────────────────────────────────
class StudentBloc extends Bloc<StudentEvent, StudentState> {
  StudentBloc() : super(StudentInitial()) {
    on<LoadStudents>    (_onLoad);
    on<SearchStudents>  (_onSearch);
    on<FilterStudents>  (_onFilter);
    on<ClearFilter>     (_onClearFilter);
    on<DeleteStudent>   (_onDelete);
    on<AddStudent>      (_onAdd);
    on<UpdateStudent>   (_onUpdate);
    on<AssignRFIDCard>  (_onAssignRFID);
    on<UnassignRFIDCard>(_onUnassignRFID);
  }

  Future<void> _onLoad(
    LoadStudents event,
    Emitter<StudentState> emit,
  ) async {
    emit(StudentLoading());
    await Future.delayed(const Duration(milliseconds: 700));
    final students = StudentModel.mockList;
    emit(StudentLoaded(
      allStudents:      students,
      filteredStudents: students,
      activeFilter:     const StudentFilter(),
    ));
  }

  Future<void> _onSearch(
    SearchStudents event,
    Emitter<StudentState> emit,
  ) async {
    if (state is! StudentLoaded) return;
    final current = state as StudentLoaded;
    final q       = event.query.toLowerCase().trim();
    final filtered = q.isEmpty
        ? current.allStudents
        : current.allStudents.where((s) {
            return s.name.toLowerCase().contains(q) ||
                   s.rollNumber.toLowerCase().contains(q) ||
                   s.className.toLowerCase().contains(q);
          }).toList();
    emit(current.copyWith(
      filteredStudents: filtered,
      activeFilter: current.activeFilter.copyWith(searchQuery: q),
    ));
  }

  Future<void> _onFilter(
    FilterStudents event,
    Emitter<StudentState> emit,
  ) async {
    if (state is! StudentLoaded) return;
    final current  = state as StudentLoaded;
    final f        = event.filter;
    final filtered = current.allStudents.where((s) {
      if (f.grade   != null && s.grade   != f.grade)   return false;
      if (f.section != null && s.section != f.section) return false;
      if (f.status  != null && s.status  != f.status)  return false;
      if (f.hasRfid != null) {
        final has = s.rfidCard != null;
        if (has != f.hasRfid) return false;
      }
      return true;
    }).toList();
    emit(current.copyWith(
      filteredStudents: filtered,
      activeFilter:     f,
    ));
  }

  Future<void> _onClearFilter(
    ClearFilter event,
    Emitter<StudentState> emit,
  ) async {
    if (state is! StudentLoaded) return;
    final current = state as StudentLoaded;
    emit(current.copyWith(
      filteredStudents: current.allStudents,
      activeFilter:     const StudentFilter(),
    ));
  }

  Future<void> _onDelete(
    DeleteStudent event,
    Emitter<StudentState> emit,
  ) async {
    if (state is! StudentLoaded) return;
    final current = state as StudentLoaded;
    emit(current.copyWith(isSubmitting: true));
    await Future.delayed(const Duration(milliseconds: 600));
    final updated = current.allStudents
        .where((s) => s.id != event.id)
        .toList();
    emit(current.copyWith(
      allStudents:      updated,
      filteredStudents: updated,
      isSubmitting:     false,
    ));
    emit(StudentActionSuccess('Student deleted successfully'));
  }

  Future<void> _onAdd(
    AddStudent event,
    Emitter<StudentState> emit,
  ) async {
    if (state is! StudentLoaded) return;
    final current = state as StudentLoaded;
    emit(current.copyWith(isSubmitting: true));
    await Future.delayed(const Duration(milliseconds: 800));
    final updated = [...current.allStudents, event.student];
    emit(current.copyWith(
      allStudents:      updated,
      filteredStudents: updated,
      isSubmitting:     false,
    ));
    emit(StudentActionSuccess('Student added successfully'));
  }

  Future<void> _onUpdate(
    UpdateStudent event,
    Emitter<StudentState> emit,
  ) async {
    if (state is! StudentLoaded) return;
    final current = state as StudentLoaded;
    emit(current.copyWith(isSubmitting: true));
    await Future.delayed(const Duration(milliseconds: 800));
    final updated = current.allStudents
        .map((s) => s.id == event.student.id ? event.student : s)
        .toList();
    emit(current.copyWith(
      allStudents:      updated,
      filteredStudents: updated,
      isSubmitting:     false,
    ));
    emit(StudentActionSuccess('Student updated successfully'));
  }

  Future<void> _onAssignRFID(
    AssignRFIDCard event,
    Emitter<StudentState> emit,
  ) async {
    if (state is! StudentLoaded) return;
    final current = state as StudentLoaded;
    emit(current.copyWith(isSubmitting: true));
    await Future.delayed(const Duration(milliseconds: 600));
    final card = RFIDCard(
      id: DateTime.now().millisecondsSinceEpoch,
      uid: event.uid,
      isActive: true,
      assignedAt: DateTime.now(),
    );
    final updated = current.allStudents.map((s) {
      return s.id == event.studentId ? s.copyWith(rfidCard: card) : s;
    }).toList();
    emit(current.copyWith(
      allStudents:      updated,
      filteredStudents: updated,
      isSubmitting:     false,
    ));
    emit(StudentActionSuccess('RFID card assigned successfully'));
  }

  Future<void> _onUnassignRFID(
    UnassignRFIDCard event,
    Emitter<StudentState> emit,
  ) async {
    if (state is! StudentLoaded) return;
    final current = state as StudentLoaded;
    emit(current.copyWith(isSubmitting: true));
    await Future.delayed(const Duration(milliseconds: 600));
    final updated = current.allStudents.map((s) {
      return s.id == event.studentId ? s.copyWith(rfidCard: null) : s;
    }).toList();
    emit(current.copyWith(
      allStudents:      updated,
      filteredStudents: updated,
      isSubmitting:     false,
    ));
    emit(StudentActionSuccess('RFID card unassigned'));
  }
}
