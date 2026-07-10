// ─────────────────────────────────────────────────────────
//  Role Selector Tabs
// ─────────────────────────────────────────────────────────
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:school_rfid_system/core/constants/app_colors.dart';
import 'package:school_rfid_system/core/constants/app_text_styles.dart';
import 'package:school_rfid_system/features/auth/domain/user_model.dart';

class RoleTabs extends StatelessWidget {
  final UserRole selected;
  final ValueChanged<UserRole> onChanged;

  const RoleTabs({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:     const EdgeInsets.all(4),
      decoration:  BoxDecoration(
        color:        AppColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border:       Border.all(color: AppColors.border),
      ),
      child: Row(
        children: UserRole.values.map((role) {
          final isSelected = role == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(role),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:  const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color:        isSelected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  role.label,
                  textAlign: TextAlign.center,
                  style:     AppTextStyles.labelLarge.copyWith(
                    color:      isSelected ? AppColors.bgDark : AppColors.textHint,
                    fontWeight: isSelected ? FontWeight.w700  : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}