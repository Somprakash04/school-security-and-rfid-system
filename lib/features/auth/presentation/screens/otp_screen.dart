
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_rfid_system/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_rfid_system/core/theme/app_colors.dart';
import 'package:school_rfid_system/core/theme/app_text_styles.dart';
import 'package:school_rfid_system/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:school_rfid_system/shared/widgets/shared_widgets.dart';
import 'package:school_rfid_system/features/auth/presentation/widgets/step_indecator.dart';

enum OtpPurpose { passwordReset, phoneVerification }

class OtpScreen extends StatefulWidget {
  final String     email;
  final OtpPurpose otpPurpose;

  const OtpScreen({
    super.key,
    required this.email,
    required this.otpPurpose,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  static const int _otpLength = 6;
  static const int _timerSeconds = 300; // 5 min

  final List<TextEditingController> _controllers =
      List.generate(_otpLength, (_) => TextEditingController());
  final List<FocusNode> _focusNodes =
      List.generate(_otpLength, (_) => FocusNode());

  late Timer _timer;
  int  _remainingSeconds = _timerSeconds;
  bool _canResend        = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _remainingSeconds = _timerSeconds;
    _canResend        = false;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remainingSeconds <= 0) {
        _timer.cancel();
        setState(() => _canResend = true);
        return;
      }
      setState(() => _remainingSeconds--);
    });
  }

  String get _formattedTime {
    final m = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  String get _otpValue =>
      _controllers.map((c) => c.text).join();

  void _onDigitChanged(String value, int index) {
    if (value.isNotEmpty) {
      if (index < _otpLength - 1) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }
    }
    setState(() {});
    if (_otpValue.length == _otpLength) {
      _verifyOtp();
    }
  }

  void _onKeyEvent(RawKeyEvent event, int index) {
    if (event is RawKeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _controllers[index].text.isEmpty &&
        index > 0) {
      _focusNodes[index - 1].requestFocus();
      _controllers[index - 1].clear();
      setState(() {});
    }
  }

  void _verifyOtp() {
    if (_otpValue.length < _otpLength) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter all 6 digits'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }
    context.read<AuthBloc>().add(
      VerifyOtpRequested(email: widget.email, otp: _otpValue),
    );
  }

  void _resendOtp() {
    if (!_canResend) return;
    _timer.cancel();
    for (final c in _controllers) {
      c.clear();
    }
    _focusNodes[0].requestFocus();
    _startTimer();
    context.read<AuthBloc>().add(
      SendOtpRequested(email: widget.email),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is OtpVerified) {
          if (widget.otpPurpose == OtpPurpose.passwordReset) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => ResetPasswordScreen(
                  email: widget.email,
                  otp:   _otpValue,
                ),
              ),
            );
          }
        } else if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:         Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
          // Clear OTP boxes on error
          for (final c in _controllers) {
            c.clear();
          }
          _focusNodes[0].requestFocus();
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return Scaffold(
          backgroundColor: AppColors.bgDeep,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  const BackIconButton(),
                  const SizedBox(height: 32),

                  // ── Icon ──────────────────────────────────
                  Center(child: _OtpIconWidget()),
                  const SizedBox(height: 32),

                  // ── Step indicator ─────────────────────────
                  const StepIndicator(currentStep: 3, totalSteps: 3),
                  const SizedBox(height: 28),

                  // ── Title ─────────────────────────────────
                  Center(
                    child: Text(
                      'Verify your identity',
                      style: AppTextStyles.displayMedium,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        text:  'We sent a 6-digit code to\n',
                        style: AppTextStyles.bodyMedium,
                        children: [
                          TextSpan(
                            text:  _maskEmail(widget.email),
                            style: AppTextStyles.bodyMedium.copyWith(
                              color:      AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 36),

                  // ── OTP Boxes ──────────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(
                      _otpLength,
                      (i) => _OtpDigitBox(
                        controller: _controllers[i],
                        focusNode:  _focusNodes[i],
                        onChanged:  (v) => _onDigitChanged(v, i),
                        onKey:      (e) => _onKeyEvent(e, i),
                        isFilled:   _controllers[i].text.isNotEmpty,
                        isFocused:  _focusNodes[i].hasFocus,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Timer ──────────────────────────────────
                  Center(
                    child: _canResend
                        ? const SizedBox.shrink()
                        : RichText(
                            text: TextSpan(
                              text:  'Code expires in ',
                              style: AppTextStyles.bodyMedium,
                              children: [
                                TextSpan(
                                  text:  _formattedTime,
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color:      AppColors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                  const SizedBox(height: 10),

                  // ── Resend ─────────────────────────────────
                  Center(
                    child: GestureDetector(
                      onTap: _canResend ? _resendOtp : null,
                      child: RichText(
                        text: TextSpan(
                          text:  "Didn't receive it? ",
                          style: AppTextStyles.bodyMedium,
                          children: [
                            TextSpan(
                              text:  'Resend OTP',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color:      _canResend
                                              ? AppColors.primary
                                              : AppColors.textHint,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // ── Verify Button ──────────────────────────
                  PrimaryButton(
                    label:     'Verify Code',
                    isLoading: isLoading,
                    onPressed: _otpValue.length == _otpLength
                                 ? _verifyOtp
                                 : null,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _maskEmail(String email) {
    final parts = email.split('@');
    if (parts.length != 2) return email;
    final name   = parts[0];
    final domain = parts[1];
    final masked = name.length > 3
        ? '${name.substring(0, 3)}${'•' * (name.length - 3)}'
        : name;
    return '$masked@$domain';
  }
}

// ─────────────────────────────────────────────────────────
//  OTP Icon widget
// ─────────────────────────────────────────────────────────
class _OtpIconWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width:  80,
          height: 80,
          decoration: BoxDecoration(
            color:        AppColors.bgCard,
            borderRadius: BorderRadius.circular(22),
            border:       Border.all(color: AppColors.borderLight),
          ),
          child: const Icon(
            Icons.mark_email_read_outlined,
            size:  38,
            color: AppColors.primary,
          ),
        ),
        Positioned(
          top:   -8,
          right: -8,
          child: Container(
            width:  26,
            height: 26,
            decoration: BoxDecoration(
              color:        AppColors.primary,
              shape:        BoxShape.circle,
              border:       Border.all(color: AppColors.bgDeep, width: 2),
            ),
            child: Center(
              child: Text(
                '6',
                style: AppTextStyles.labelLarge.copyWith(
                  color:      AppColors.bgDark,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────
//  Single OTP digit box
// ─────────────────────────────────────────────────────────
class _OtpDigitBox extends StatelessWidget {
  final TextEditingController      controller;
  final FocusNode                  focusNode;
  final ValueChanged<String>       onChanged;
  final void Function(RawKeyEvent) onKey;
  final bool                       isFilled;
  final bool                       isFocused;

  const _OtpDigitBox({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onKey,
    required this.isFilled,
    required this.isFocused,
  });

  @override
  Widget build(BuildContext context) {
    return RawKeyboardListener(
      focusNode: FocusNode(),
      onKey:     onKey,
      child: SizedBox(
        width:  46,
        height: 56,
        child: TextFormField(
          controller:    controller,
          focusNode:     focusNode,
          textAlign:     TextAlign.center,
          maxLength:     1,
          keyboardType:  TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged:     onChanged,
          style: AppTextStyles.headlineMedium.copyWith(
            color: isFilled ? AppColors.primary : AppColors.textPrimary,
          ),
          cursorColor: AppColors.primary,
          decoration: InputDecoration(
            counterText: '',
            filled:      true,
            fillColor:   isFilled
                           ? AppColors.primary.withOpacity(0.08)
                           : AppColors.bgCardLight,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:   const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: isFilled ? AppColors.primary : AppColors.border,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
