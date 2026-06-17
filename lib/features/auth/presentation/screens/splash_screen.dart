import 'package:flutter/material.dart';
import 'package:school_rfid_system/core/constants/app_colors.dart';
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        backgroundColor: AppColors.bgDark,
        leading: const Icon(Icons.arrow_back, color: AppColors.primaryDim,),

      ),
    );
  }
}


