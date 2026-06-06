import 'package:flutter/material.dart';
import 'package:school_rfid_system/core/theme/app_button_type.dart';
import 'package:school_rfid_system/core/theme/app_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  @override
  Widget build(BuildContext context) {
    final userNameController = TextEditingController();
    final passwordController = TextEditingController();
    bool rememberMe = false;
    return Scaffold(
      appBar: AppBar(title: Text("Login Screen")),
      body: Center(
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          height: 400,
          decoration: BoxDecoration(
            color: Colors.indigo.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppTextField(
                controller: userNameController,
                hintText: "User Name",
                prefixIcon: Icons.person_2_rounded,
              ),
              SizedBox(height: 12),
              AppTextField(
                controller: passwordController,
                hintText: "Password",
                prefixIcon: Icons.lock_open_outlined,
                obscureText: true,
              ),
              // Remember Me checkbox
              SizedBox(height: 36,),
              AppButton(text: "Login", onPressed: (){})
            ],
          ),
        ),
      ),
    );
  }
}
