import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:school_rfid_system/core/constants/app_constants.dart';
import 'package:school_rfid_system/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_rfid_system/core/theme/app_colors.dart';
import 'package:school_rfid_system/core/theme/app_text_styles.dart';
import 'package:school_rfid_system/features/auth/presentation/widgets/role_tab.dart';
import 'package:school_rfid_system/shared/widgets/shared_widgets.dart';
import 'package:school_rfid_system/features/auth/domain/user_model.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  UserRole _role = UserRole.admin;

  late final AnimationController _animCtrl;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeIn));
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));

    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _onLogin() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(
      LoginRequested(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
        role: _role,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          // GoRouter will redirect based on role
          context.go(state.user.role.dashboardRoute);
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
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.disabled,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        // const BackIconButton(),
                        const SizedBox(height: 28),

                        // ── Header ─────────────────────────────
                        Text(
                          'Welcome back',
                          style: AppTextStyles.displayMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Sign in to your EduGuard account',
                          style: AppTextStyles.bodyMedium,
                        ),
                        const SizedBox(height: 28),

                        // ── Role Tabs ──────────────────────────
                        RoleTabs(
                          selected: _role,
                          onChanged: (r) => setState(() => _role = r),
                        ),
                        const SizedBox(height: 24),

                        // ── Email field ────────────────────────
                        AppTextField(
                          controller: _emailCtrl,
                          label: 'Email / Employee ID',
                          hint: 'admin@school.edu',
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          prefixIcon: const Padding(
                            padding: EdgeInsets.all(14),
                            child: Icon(
                              Icons.alternate_email_rounded,
                              size: 20,
                              color: AppColors.textHint,
                            ),
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'Email is required';
                            }
                            if (!v.contains('@')) {
                              return 'Enter a valid email';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // ── Password field ─────────────────────
                        AppTextField(
                          controller: _passCtrl,
                          label: 'Password',
                          hint: '••••••••',
                          obscureText: _obscure,
                          textInputAction: TextInputAction.done,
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
                              _obscure
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              size: 20,
                              color: AppColors.textHint,
                            ),
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty)
                              return 'Password is required';
                            if (v.length < 6) return 'Min 6 characters';
                            return null;
                          },
                        ),
                        const SizedBox(height: 10),

                        // ── Forgot link ────────────────────────
                        Align(
                          alignment: Alignment.centerRight,
                          child: GestureDetector(
                            onTap: () {
                              context.push(RouteNames.forgotPassword);
                            },
                            child: Text(
                              'Forgot password?',
                              style: AppTextStyles.labelLarge.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),

                        // ── Sign In button ─────────────────────
                        PrimaryButton(
                          label: 'Sign In',
                          isLoading: isLoading,
                          onPressed: _onLogin,
                        ),

                        const SizedBox(height: 24),
                        const LabelDivider(label: 'or continue with'),

                        // ── Contact admin note ─────────────────
                        Center(
                          child: RichText(
                            text: TextSpan(
                              text: 'New to EduGuard? ',
                              style: AppTextStyles.bodyMedium,
                              children: [
                                TextSpan(
                                  text: 'Contact your school admin',
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
