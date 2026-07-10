// lib/features/students/presentation/widgets/student_widgets.dart

import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../../domain/student_model.dart';

// ─────────────────────────────────────────────────────────
//  StudentAvatar
// ─────────────────────────────────────────────────────────
class StudentAvatar extends StatelessWidget {
  final StudentModel student;
  final double       size;

  const StudentAvatar({super.key, required this.student, this.size = 44});

  Color get _genderColor {
    switch (student.gender) {
      case Gender.female: return AppColors.adminColor;
      case Gender.male:   return AppColors.studentColor;
      case Gender.other:  return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width:  size,
      height: size,
      decoration: BoxDecoration(
        color:        _genderColor.withOpacity(0.14),
        borderRadius: BorderRadius.circular(size * 0.28),
        border:       Border.all(color: _genderColor.withOpacity(0.3)),
      ),
      child: Center(
        child: Text(
          student.initials,
          style: TextStyle(
            fontSize:   size * 0.32,
            fontWeight: FontWeight.w800,
            color:      _genderColor,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
//  StudentListTile  (used in list screen)
// ─────────────────────────────────────────────────────────
class StudentListTile extends StatelessWidget {
  final StudentModel student;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const StudentListTile({
    super.key,
    required this.student,
    required this.onTap,
    this.onLongPress,
  });

  Color get _statusColor {
    switch (student.status) {
      case StudentStatus.active:      return AppColors.success;
      case StudentStatus.inactive:    return AppColors.error;
      case StudentStatus.graduated:   return AppColors.info;
      case StudentStatus.transferred: return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap:       onTap,
      onLongPress: onLongPress,
      child: Container(
        margin:     const EdgeInsets.only(bottom: 10),
        padding:    const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color:        AppColors.bgCard,
          borderRadius: BorderRadius.circular(16),
          border:       Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            // Avatar
            StudentAvatar(student: student),
            const SizedBox(width: 14),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          student.name,
                          style: AppTextStyles.titleMedium.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      StatusChip(
                        label: student.status.label,
                        color: _statusColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${student.rollNumber} · Class ${student.className}',
                    style: AppTextStyles.bodyMedium.copyWith(fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      // RFID badge
                      _RFIDBadge(hasCard: student.rfidCard != null,
                        isActive: student.rfidCard?.isActive ?? false),
                      const SizedBox(width: 8),
                      // Attendance bar
                      Expanded(
                        child: _MiniAttendanceBar(
                          rate: student.attendanceRate,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),
            const Icon(Icons.chevron_right_rounded,
              size: 18, color: AppColors.textHint),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
//  RFID Badge (small pill)
// ─────────────────────────────────────────────────────────
class _RFIDBadge extends StatelessWidget {
  final bool hasCard;
  final bool isActive;

  const _RFIDBadge({required this.hasCard, required this.isActive});

  @override
  Widget build(BuildContext context) {
    final color = !hasCard
        ? AppColors.textHint
        : isActive
            ? AppColors.primary
            : AppColors.error;
    final label = !hasCard ? 'No Card' : isActive ? 'RFID ✓' : 'Card Off';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color:        color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(6),
        border:       Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.credit_card_rounded, size: 11, color: color),
          const SizedBox(width: 4),
          Text(label,
            style: AppTextStyles.labelSmall.copyWith(
              color: color, fontWeight: FontWeight.w600,
            )),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
//  Mini attendance bar
// ─────────────────────────────────────────────────────────
class _MiniAttendanceBar extends StatelessWidget {
  final double rate;
  const _MiniAttendanceBar({required this.rate});

  Color get _color {
    if (rate >= 0.85) return AppColors.success;
    if (rate >= 0.70) return AppColors.warning;
    return AppColors.error;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value:           rate,
              backgroundColor: AppColors.border,
              valueColor:      AlwaysStoppedAnimation<Color>(_color),
              minHeight:       4,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '${(rate * 100).toStringAsFixed(0)}%',
          style: AppTextStyles.labelSmall.copyWith(
            color: _color, fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────
//  FilterChipRow
// ─────────────────────────────────────────────────────────
class FilterChipRow extends StatelessWidget {
  final StudentFilter      filter;
  final VoidCallback       onClear;
  final VoidCallback       onShowFilter;

  const FilterChipRow({
    super.key,
    required this.filter,
    required this.onClear,
    required this.onShowFilter,
  });

  @override
  Widget build(BuildContext context) {
    final chips = <_FilterChipData>[];

    if (filter.grade   != null) chips.add(_FilterChipData('Grade ${filter.grade}'));
    if (filter.section != null) chips.add(_FilterChipData('Section ${filter.section}'));
    if (filter.status  != null) chips.add(_FilterChipData(filter.status!.label));
    if (filter.hasRfid != null)
      chips.add(_FilterChipData(filter.hasRfid! ? 'Has RFID' : 'No RFID'));

    if (chips.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            ...chips.map(
              (c) => Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color:        AppColors.primary.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(100),
                  border:       Border.all(color: AppColors.primary.withOpacity(0.3)),
                ),
                child: Text(c.label,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.primary, fontWeight: FontWeight.w600,
                  )),
              ),
            ),
            GestureDetector(
              onTap: onClear,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color:        AppColors.error.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(100),
                  border:       Border.all(color: AppColors.error.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.close_rounded, size: 12, color: AppColors.error),
                    const SizedBox(width: 4),
                    Text('Clear', style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.error, fontWeight: FontWeight.w600,
                    )),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChipData {
  final String label;
  const _FilterChipData(this.label);
}

// ─────────────────────────────────────────────────────────
//  StudentSearchBar
// ─────────────────────────────────────────────────────────
class StudentSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String>  onChanged;
  final VoidCallback          onFilterTap;
  final bool                  hasActiveFilter;

  const StudentSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onFilterTap,
    required this.hasActiveFilter,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color:        AppColors.bgCard,
              borderRadius: BorderRadius.circular(12),
              border:       Border.all(color: AppColors.border),
            ),
            child: TextField(
              controller: controller,
              onChanged:  onChanged,
              style:      AppTextStyles.bodyLarge,
              cursorColor: AppColors.primary,
              decoration: InputDecoration(
                hintText:    'Search name, roll no, class…',
                hintStyle:   AppTextStyles.bodyMedium.copyWith(color: AppColors.textHint),
                prefixIcon:  const Icon(Icons.search_rounded,
                  size: 20, color: AppColors.textHint),
                suffixIcon: controller.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded,
                          size: 18, color: AppColors.textHint),
                        onPressed: () {
                          controller.clear();
                          onChanged('');
                        },
                      )
                    : null,
                border:         InputBorder.none,
                enabledBorder:  InputBorder.none,
                focusedBorder:  InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 14,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        // Filter button
        Stack(
          children: [
            GestureDetector(
              onTap: onFilterTap,
              child: Container(
                width:  48,
                height: 48,
                decoration: BoxDecoration(
                  color: hasActiveFilter
                      ? AppColors.primary.withOpacity(0.15)
                      : AppColors.bgCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: hasActiveFilter
                        ? AppColors.primary.withOpacity(0.4)
                        : AppColors.border,
                  ),
                ),
                child: Icon(
                  Icons.tune_rounded,
                  size:  20,
                  color: hasActiveFilter ? AppColors.primary : AppColors.textHint,
                ),
              ),
            ),
            if (hasActiveFilter)
              Positioned(
                top: 7, right: 7,
                child: Container(
                  width:  7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: AppColors.primary, shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────
//  EmptyStudentState
// ─────────────────────────────────────────────────────────
class EmptyStudentState extends StatelessWidget {
  final bool isFiltered;
  final VoidCallback onAdd;

  const EmptyStudentState({
    super.key,
    required this.isFiltered,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width:  80,
            height: 80,
            decoration: BoxDecoration(
              color:        AppColors.bgCard,
              borderRadius: BorderRadius.circular(22),
              border:       Border.all(color: AppColors.border),
            ),
            child: Icon(
              isFiltered ? Icons.search_off_rounded : Icons.people_outline_rounded,
              size:  36,
              color: AppColors.textHint,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            isFiltered ? 'No students found' : 'No students yet',
            style: AppTextStyles.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            isFiltered
                ? 'Try adjusting your filters or search query'
                : 'Add your first student to get started',
            style:     AppTextStyles.bodyMedium,
            textAlign: TextAlign.center,
          ),
          if (!isFiltered) ...[
            const SizedBox(height: 24),
            SizedBox(
              width: 180,
              child: PrimaryButton(
                label:     'Add Student',
                icon:      Icons.person_add_rounded,
                onPressed: onAdd,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
