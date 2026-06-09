import 'package:flutter/material.dart';
import 'package:school_rfid_system/core/theme/app_button_type.dart';
import 'package:school_rfid_system/shared/widgets/app_text_field.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final emailController = TextEditingController();
    final nameController = TextEditingController();
    final passwordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    return Scaffold(
      appBar: AppBar(title: Text("Sign Up Screen")),
      body: Center(
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          height: 500,
          decoration: BoxDecoration(
            color: Colors.indigo.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppTextField(
                controller: nameController,
                hintText: "Your name",
                prefixIcon: Icons.person,
              ),
              SizedBox(height: 12),
              AppTextField(
                controller: emailController,
                hintText: "sparun1234@gmai.com",
                prefixIcon: Icons.email_outlined,
              ),
              SizedBox(height: 12),

              AppTextField(
                controller: passwordController,
                hintText: "Password",
                prefixIcon: Icons.lock_open_outlined,
              ),
              SizedBox(height: 12),

              AppTextField(
                controller: confirmPasswordController,
                hintText: "Confirm Password",
                prefixIcon: Icons.lock_clock_outlined,
              ),
              SizedBox(height: 36,),
              // AppButton(text: "Sign Up", onPressed: (){})
              PrimaryButton(label: "Sign Up")
            ],
          ),
        ),
      ),
    );
  }
}
