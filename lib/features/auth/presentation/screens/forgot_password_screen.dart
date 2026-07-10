import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_rfid_system/core/constants/app_colors.dart';
import 'package:school_rfid_system/core/constants/app_text_styles.dart';
import 'package:school_rfid_system/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_rfid_system/features/auth/presentation/screens/otp_screen.dart';
import 'package:school_rfid_system/features/auth/presentation/widgets/step_indecator.dart';
import 'package:school_rfid_system/shared/widgets/shared_widgets.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey   = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  void _sendOtp() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(
      SendOtpRequested(email: _emailCtrl.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is OtpSent) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => OtpScreen(
                email:     state.email,
                otpPurpose: OtpPurpose.passwordReset,
              ),
            ),
          );
        } else if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:         Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return Scaffold(
          backgroundColor: AppColors.bgDeep,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    const BackIconButton(),
                    const SizedBox(height: 32),

                    // ── Lock Illustration ──────────────────────
                    Center(
                      child: _LockIllustration(),
                    ),
                    const SizedBox(height: 36),

                    // ── Step progress ──────────────────────────
                    const StepIndicator(currentStep: 1, totalSteps: 3),
                    const SizedBox(height: 28),

                    // ── Header ─────────────────────────────────
                    Text('Reset your\npassword', style: AppTextStyles.displayMedium),
                    const SizedBox(height: 12),
                    Text(
                      'Enter your registered email address. We\'ll send a 6-digit OTP to verify your identity.',
                      style: AppTextStyles.bodyMedium,
                    ),
                    const SizedBox(height: 32),

                    // ── Email Field ────────────────────────────
                    AppTextField(
                      controller:   _emailCtrl,
                      label:        'Registered Email',
                      hint:         'your@school.edu',
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: const Padding(
                        padding: EdgeInsets.all(14),
                        child: Icon(Icons.mail_outline_rounded,
                            size: 20, color: AppColors.textHint),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Email is required';
                        if (!v.contains('@')) return 'Enter a valid email';
                        return null;
                      },
                    ),
                    const SizedBox(height: 32),

                    // ── Send OTP Button ────────────────────────
                    PrimaryButton(
                      label:     'Send OTP',
                      icon:      Icons.send_rounded,
                      isLoading: isLoading,
                      onPressed: _sendOtp,
                    ),

                    const SizedBox(height: 24),

                    // ── Back to login ──────────────────────────
                    Center(
                      child: GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: RichText(
                          text: TextSpan(
                            text:  'Remember your password? ',
                            style: AppTextStyles.bodyMedium,
                            children: [
                              TextSpan(
                                text:  'Sign In',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color:      AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
// ─────────────────────────────────────────────────────────
//  Lock illustration widget
// ─────────────────────────────────────────────────────────
class _LockIllustration extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // dashed ring
        Container(
          width:  110,
          height: 110,
          decoration: BoxDecoration(
            shape:  BoxShape.circle,
            border: Border.all(
              color: AppColors.primary.withOpacity(0.2),
              width: 1,
              // TODO: use dashed_border package for dashed style
            ),
          ),
        ),
        // main box
        Container(
          width:  88,
          height: 88,
          decoration: BoxDecoration(
            color:        AppColors.bgCard,
            borderRadius: BorderRadius.circular(24),
            border:       Border.all(color: AppColors.borderLight),
          ),
          child: const Icon(
            Icons.lock_outline_rounded,
            size:  40,
            color: AppColors.primary,
          ),
        ),
        // green dot
        Positioned(
          top:   4,
          right: 10,
          child: Container(
            width:  14,
            height: 14,
            decoration: BoxDecoration(
              color:  AppColors.primary,
              shape:  BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color:       AppColors.primary.withOpacity(0.5),
                  blurRadius:  8,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
