import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_rfid_system/core/constants/app_colors.dart';
import 'package:school_rfid_system/core/constants/app_text_styles.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.bgDark,
      primaryColor: AppColors.primary,
      colorScheme: const ColorScheme.dark(
        primary:   AppColors.primary,
        secondary: AppColors.primaryDark,
        surface:   AppColors.bgCard,
        error:     AppColors.error,
        onPrimary: AppColors.bgDark,
        onSurface: AppColors.textPrimary,
      ),

      // AppBar
      appBarTheme: const AppBarTheme(
        backgroundColor:  AppColors.bgDark,
        elevation:        0,
        centerTitle:      false,
        iconTheme:        IconThemeData(color: AppColors.textPrimary),
        titleTextStyle:   AppTextStyles.titleLarge,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor:           Colors.transparent,
          statusBarIconBrightness:  Brightness.light,
        ),
      ),

      // InputDecoration
      inputDecorationTheme: InputDecorationTheme(
        filled:           true,
        fillColor:        AppColors.bgCardLight,
        contentPadding:   const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle:        AppTextStyles.bodyMedium.copyWith(color: AppColors.textHint),
        labelStyle:       AppTextStyles.labelLarge,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:   const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:   const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:   const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:   const BorderSide(color: AppColors.error),
        ),
      ),

      // ElevatedButton
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor:    AppColors.primary,
          foregroundColor:    AppColors.bgDark,
          minimumSize:        const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle:          AppTextStyles.buttonText,
          elevation:          0,
        ),
      ),

      // OutlinedButton
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor:    AppColors.textSecond,
          minimumSize:        const Size(double.infinity, 52),
          side:               const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle:          AppTextStyles.bodyLarge,
        ),
      ),

      // Card
      cardTheme: CardThemeData(
        color:        AppColors.bgCard,
        elevation:    0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border),
        ),
      ),

      // Divider
      dividerTheme: const DividerThemeData(
        color:     AppColors.border,
        thickness: 1,
      ),

      // SnackBar
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.bgCardLight,
        contentTextStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.textPrimary),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),

      textTheme: const TextTheme(
        displayLarge:   AppTextStyles.displayLarge,
        displayMedium:  AppTextStyles.displayMedium,
        headlineMedium: AppTextStyles.headlineMedium,
        titleLarge:     AppTextStyles.titleLarge,
        titleMedium:    AppTextStyles.titleMedium,
        bodyLarge:      AppTextStyles.bodyLarge,
        bodyMedium:     AppTextStyles.bodyMedium,
        labelLarge:     AppTextStyles.labelLarge,
        labelSmall:     AppTextStyles.labelSmall,
      ),
    );
  }
}