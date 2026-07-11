import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:school_rfid_system/core/constants/app_constants.dart';
import 'package:school_rfid_system/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_rfid_system/core/theme/app_colors.dart';
import 'package:school_rfid_system/core/theme/app_text_styles.dart';
import 'package:school_rfid_system/shared/widgets/shared_widgets.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String email;
  final String otp;

  const ResetPasswordScreen({
    super.key,
    required this.email,
    required this.otp,
  });

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _newPassCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  // password strength
  double _strength = 0;
  String _strengthLabel = '';
  Color _strengthColor = AppColors.border;

  @override
  void dispose() {
    _newPassCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _checkStrength(String value) {
    double s = 0;
    if (value.length >= 8) s += 0.25;
    if (value.contains(RegExp(r'[A-Z]'))) s += 0.25;
    if (value.contains(RegExp(r'[0-9]'))) s += 0.25;
    if (value.contains(RegExp(r'[!@#\$&*~]'))) s += 0.25;

    String label;
    Color color;
    if (s <= 0.25) {
      label = 'Weak';
      color = AppColors.error;
    } else if (s <= 0.50) {
      label = 'Fair';
      color = AppColors.warning;
    } else if (s <= 0.75) {
      label = 'Good';
      color = AppColors.info;
    } else {
      label = 'Strong';
      color = AppColors.success;
    }

    setState(() {
      _strength = s;
      _strengthLabel = label;
      _strengthColor = color;
    });
  }

  void _resetPassword() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(
      ResetPasswordRequested(
        email: widget.email,
        otp: widget.otp,
        newPassword: _newPassCtrl.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is PasswordResetSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Password reset successfully!'),
              backgroundColor: AppColors.success,
            ),
          );
          context.go(RouteNames.login);
        } else if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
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

                    // ── Success icon ───────────────────────────
                    Center(
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: AppColors.bgCard,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: AppColors.borderLight),
                        ),
                        child: const Icon(
                          Icons.lock_reset_rounded,
                          size: 38,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    Text(
                      'Create new\npassword',
                      style: AppTextStyles.displayMedium,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Your new password must be at least 8 characters and contain uppercase, numbers, and symbols.',
                      style: AppTextStyles.bodyMedium,
                    ),
                    const SizedBox(height: 32),

                    // ── New Password ───────────────────────────
                    AppTextField(
                      controller: _newPassCtrl,
                      label: 'New Password',
                      hint: 'Min. 8 characters',
                      obscureText: _obscureNew,
                      prefixIcon: const Padding(
                        padding: EdgeInsets.all(14),
                        child: Icon(
                          Icons.lock_outline_rounded,
                          size: 20,
                          color: AppColors.textHint,
                        ),
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureNew
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 20,
                          color: AppColors.textHint,
                        ),
                        onPressed: () =>
                            setState(() => _obscureNew = !_obscureNew),
                      ),
                      onChanged: _checkStrength,
                      validator: (v) {
                        if (v == null || v.isEmpty)
                          return 'Password is required';
                        if (v.length < 8) return 'Min 8 characters';
                        return null;
                      },
                    ),

                    // ── Strength bar ───────────────────────────
                    if (_newPassCtrl.text.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _PasswordStrengthBar(
                        strength: _strength,
                        label: _strengthLabel,
                        color: _strengthColor,
                      ),
                    ],

                    const SizedBox(height: 16),

                    // ── Confirm Password ───────────────────────
                    AppTextField(
                      controller: _confirmCtrl,
                      label: 'Confirm Password',
                      hint: 'Re-enter new password',
                      obscureText: _obscureConfirm,
                      prefixIcon: const Padding(
                        padding: EdgeInsets.all(14),
                        child: Icon(
                          Icons.lock_outline_rounded,
                          size: 20,
                          color: AppColors.textHint,
                        ),
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureConfirm
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 20,
                          color: AppColors.textHint,
                        ),
                        onPressed: () =>
                            setState(() => _obscureConfirm = !_obscureConfirm),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty)
                          return 'Please confirm your password';
                        if (v != _newPassCtrl.text)
                          return 'Passwords do not match';
                        return null;
                      },
                    ),
                    const SizedBox(height: 36),

                    PrimaryButton(
                      label: 'Reset Password',
                      isLoading: isLoading,
                      onPressed: _resetPassword,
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
//  Password strength bar
// ─────────────────────────────────────────────────────────
class _PasswordStrengthBar extends StatelessWidget {
  final double strength;
  final String label;
  final Color color;

  const _PasswordStrengthBar({
    required this.strength,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: strength,
            backgroundColor: AppColors.border,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 5,
          ),
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            Text('Password strength: ', style: AppTextStyles.labelSmall),
            Text(
              label,
              style: AppTextStyles.labelSmall.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
