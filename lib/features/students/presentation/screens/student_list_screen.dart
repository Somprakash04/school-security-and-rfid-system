// lib/features/students/presentation/screens/student_list_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/student_bloc.dart';
import '../widgets/student_widgets.dart';
import '../../domain/student_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import 'add_edit_student_screen.dart';
import 'student_profile_screen.dart';

class StudentListScreen extends StatefulWidget {
  const StudentListScreen({super.key});

  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<StudentBloc>().add(LoadStudents());
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openFilterSheet(BuildContext context, StudentFilter current) {
    showModalBottomSheet(
      context:           context,
      backgroundColor:   AppColors.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      isScrollControlled: true,
      builder: (_) => BlocProvider.value(
        value: context.read<StudentBloc>(),
        child: _FilterBottomSheet(current: current),
      ),
    );
  }

  void _confirmDelete(BuildContext context, StudentModel student) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text('Delete Student', style: AppTextStyles.titleLarge),
        content: Text(
          'Are you sure you want to delete ${student.name}? This action cannot be undone.',
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecond)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<StudentBloc>().add(DeleteStudent(student.id));
            },
            child: Text('Delete',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.error, fontWeight: FontWeight.w700,
              )),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<StudentBloc, StudentState>(
      listener: (context, state) {
        if (state is StudentActionSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:         Text(state.message),
              backgroundColor: AppColors.success,
              behavior:        SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.bgDeep,
          body: SafeArea(
            child: Column(
              children: [
                // ── Header ──────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Column(
                    children: [
                      // Title row
                      Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Students',
                                style: AppTextStyles.displayMedium),
                              if (state is StudentLoaded)
                                Text(
                                  '${state.filteredStudents.length} of ${state.allStudents.length} students',
                                  style: AppTextStyles.bodyMedium,
                                ),
                            ],
                          ),
                          const Spacer(),
                          // Add button
                          GestureDetector(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BlocProvider.value(
                                  value: context.read<StudentBloc>(),
                                  child: const AddEditStudentScreen(),
                                ),
                              ),
                            ),
                            child: Container(
                              height: 42,
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              decoration: BoxDecoration(
                                color:        AppColors.primary,
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.person_add_rounded,
                                    size: 17, color: AppColors.bgDark),
                                  const SizedBox(width: 6),
                                  Text('Add',
                                    style: AppTextStyles.buttonText.copyWith(
                                      fontSize: 13,
                                    )),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Search bar
                      StudentSearchBar(
                        controller:      _searchCtrl,
                        onChanged: (q) =>
                            context.read<StudentBloc>().add(SearchStudents(q)),
                        onFilterTap: () {
                          if (state is StudentLoaded) {
                            _openFilterSheet(context, state.activeFilter);
                          }
                        },
                        hasActiveFilter: state is StudentLoaded
                            ? !state.activeFilter.isEmpty
                            : false,
                      ),
                      const SizedBox(height: 10),

                      // Active filter chips
                      if (state is StudentLoaded && !state.activeFilter.isEmpty)
                        FilterChipRow(
                          filter:       state.activeFilter,
                          onClear: () =>
                              context.read<StudentBloc>().add(ClearFilter()),
                          onShowFilter: () =>
                              _openFilterSheet(context, state.activeFilter),
                        ),
                    ],
                  ),
                ),

                // ── Body ────────────────────────────────────
                Expanded(
                  child: Builder(builder: (context) {
                    if (state is StudentLoading) {
                      return const Center(
                        child: CircularProgressIndicator(color: AppColors.primary),
                      );
                    }

                    if (state is StudentLoaded) {
                      if (state.filteredStudents.isEmpty) {
                        return EmptyStudentState(
                          isFiltered: !state.activeFilter.isEmpty ||
                              _searchCtrl.text.isNotEmpty,
                          onAdd: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BlocProvider.value(
                                value: context.read<StudentBloc>(),
                                child: const AddEditStudentScreen(),
                              ),
                            ),
                          ),
                        );
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                        itemCount: state.filteredStudents.length,
                        itemBuilder: (_, i) {
                          final student = state.filteredStudents[i];
                          return StudentListTile(
                            student: student,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BlocProvider.value(
                                  value: context.read<StudentBloc>(),
                                  child: StudentProfileScreen(
                                    student: student,
                                  ),
                                ),
                              ),
                            ),
                            onLongPress: () =>
                                _confirmDelete(context, student),
                          );
                        },
                      );
                    }

                    return const SizedBox.shrink();
                  }),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────
//  Filter Bottom Sheet
// ─────────────────────────────────────────────────────────
class _FilterBottomSheet extends StatefulWidget {
  final StudentFilter current;
  const _FilterBottomSheet({required this.current});

  @override
  State<_FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<_FilterBottomSheet> {
  late int?           _grade;
  late String?        _section;
  late StudentStatus? _status;
  late bool?          _hasRfid;

  static const _grades    = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12];
  static const _sections  = ['A', 'B', 'C', 'D'];

  @override
  void initState() {
    super.initState();
    _grade   = widget.current.grade;
    _section = widget.current.section;
    _status  = widget.current.status;
    _hasRfid = widget.current.hasRfid;
  }

  void _apply() {
    context.read<StudentBloc>().add(
      FilterStudents(StudentFilter(
        grade:   _grade,
        section: _section,
        status:  _status,
        hasRfid: _hasRfid,
      )),
    );
    Navigator.pop(context);
  }

  void _reset() {
    setState(() {
      _grade   = null;
      _section = null;
      _status  = null;
      _hasRfid = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24, 20, 24,
        MediaQuery.of(context).viewInsets.bottom + 32,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width:  40, height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color:        AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Title
          Row(
            children: [
              Text('Filter Students',
                style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.w700)),
              const Spacer(),
              TextButton(
                onPressed: _reset,
                child: Text('Reset',
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.error)),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Grade
          Text('GRADE', style: AppTextStyles.labelLarge),
          const SizedBox(height: 10),
          _WrapSelector<int>(
            items:    _grades,
            selected: _grade,
            label:    (g) => 'Grade $g',
            onSelect: (g) => setState(() => _grade = _grade == g ? null : g),
          ),
          const SizedBox(height: 20),

          // Section
          Text('SECTION', style: AppTextStyles.labelLarge),
          const SizedBox(height: 10),
          _WrapSelector<String>(
            items:    _sections,
            selected: _section,
            label:    (s) => 'Section $s',
            onSelect: (s) => setState(() => _section = _section == s ? null : s),
          ),
          const SizedBox(height: 20),

          // Status
          Text('STATUS', style: AppTextStyles.labelLarge),
          const SizedBox(height: 10),
          _WrapSelector<StudentStatus>(
            items:    StudentStatus.values,
            selected: _status,
            label:    (s) => s.label,
            onSelect: (s) => setState(() => _status = _status == s ? null : s),
          ),
          const SizedBox(height: 20),

          // RFID
          Text('RFID CARD', style: AppTextStyles.labelLarge),
          const SizedBox(height: 10),
          Row(
            children: [
              _ToggleChip(
                label:    'Has RFID',
                selected: _hasRfid == true,
                color:    AppColors.primary,
                onTap: () =>
                    setState(() => _hasRfid = _hasRfid == true ? null : true),
              ),
              const SizedBox(width: 10),
              _ToggleChip(
                label:    'No RFID',
                selected: _hasRfid == false,
                color:    AppColors.error,
                onTap: () =>
                    setState(() => _hasRfid = _hasRfid == false ? null : false),
              ),
            ],
          ),
          const SizedBox(height: 28),

          // Apply button
          PrimaryButton(label: 'Apply Filters', onPressed: _apply),
        ],
      ),
    );
  }
}

class _WrapSelector<T> extends StatelessWidget {
  final List<T>       items;
  final T?            selected;
  final String Function(T) label;
  final void Function(T)   onSelect;

  const _WrapSelector({
    required this.items,
    required this.selected,
    required this.label,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8, runSpacing: 8,
      children: items.map((item) {
        final isSelected = item == selected;
        return _ToggleChip(
          label:    label(item),
          selected: isSelected,
          color:    AppColors.primary,
          onTap:    () => onSelect(item),
        );
      }).toList(),
    );
  }
}

class _ToggleChip extends StatelessWidget {
  final String       label;
  final bool         selected;
  final Color        color;
  final VoidCallback onTap;

  const _ToggleChip({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color:        selected ? color.withOpacity(0.15) : AppColors.bgCardLight,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: selected ? color : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelLarge.copyWith(
            color:      selected ? color : AppColors.textSecond,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
