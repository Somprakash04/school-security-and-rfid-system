import 'package:flutter/material.dart';

import 'package:school_rfid_system/core/theme/app_colors.dart';
import 'package:school_rfid_system/core/theme/app_text_styles.dart';

class StepIndicator extends StatelessWidget {
  final int currentStep;
  final int totalSteps;

  const StepIndicator({super.key,
    required this.currentStep,
    required this.totalSteps,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalSteps * 2 - 1, (i) {
        if (i.isOdd) {
          // connector line
          final stepIndex = (i ~/ 2) + 1;
          final isDone = stepIndex < currentStep;
          return Expanded(
            child: Container(
              height: 1.5,
              color: isDone ? AppColors.primary : AppColors.border,
            ),
          );
        } else {
          // step circle
          final stepNum = (i ~/ 2) + 1;
          final isDone    = stepNum < currentStep;
          final isActive  = stepNum == currentStep;

          return Container(
            width:  28,
            height: 28,
            decoration: BoxDecoration(
              shape:  BoxShape.circle,
              color:  isDone
                  ? AppColors.primary
                  : isActive
                  ? Colors.transparent
                  : AppColors.bgCard,
              border: Border.all(
                color: isDone || isActive ? AppColors.primary : AppColors.border,
              ),
            ),
            child: Center(
              child: isDone
                  ? const Icon(Icons.check_rounded,
                  size: 14, color: AppColors.bgDark)
                  : Text(
                '$stepNum',
                style: AppTextStyles.labelLarge.copyWith(
                  color: isActive ? AppColors.primary : AppColors.textHint,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );
        }
      }),
    );
  }
}
