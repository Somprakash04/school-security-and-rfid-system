// ─────────────────────────────────────────────────────────
//  auth_event.dart
// ─────────────────────────────────────────────────────────
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/user_model.dart';

abstract class AuthEvent {}

class LoginRequested extends AuthEvent {
  final String   email;
  final String   password;
  final UserRole role;
  LoginRequested({
    required this.email,
    required this.password,
    required this.role,
  });
}

class LogoutRequested extends AuthEvent {}

class CheckAuthStatus extends AuthEvent {}

class SendOtpRequested extends AuthEvent {
  final String email;
  SendOtpRequested({required this.email});
}

class VerifyOtpRequested extends AuthEvent {
  final String email;
  final String otp;
  VerifyOtpRequested({required this.email, required this.otp});
}

class ResetPasswordRequested extends AuthEvent {
  final String email;
  final String otp;
  final String newPassword;
  ResetPasswordRequested({
    required this.email,
    required this.otp,
    required this.newPassword,
  });
}

// ─────────────────────────────────────────────────────────
//  auth_state.dart
// ─────────────────────────────────────────────────────────

abstract class AuthState {}

class AuthInitial        extends AuthState {}
class AuthLoading        extends AuthState {}
class AuthUnauthenticated extends AuthState {}

class AuthAuthenticated extends AuthState {
  final UserModel user;
  AuthAuthenticated({required this.user});
}

class AuthError extends AuthState {
  final String message;
  AuthError({required this.message});
}

class OtpSent extends AuthState {
  final String email;
  OtpSent({required this.email});
}

class OtpVerified extends AuthState {}

class PasswordResetSuccess extends AuthState {}

// ─────────────────────────────────────────────────────────
//  auth_bloc.dart
// ─────────────────────────────────────────────────────────

// Simulated repository — replace with real AuthRepository
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(AuthInitial()) {
    on<LoginRequested>       (_onLogin);
    on<LogoutRequested>      (_onLogout);
    on<CheckAuthStatus>      (_onCheckAuth);
    on<SendOtpRequested>     (_onSendOtp);
    on<VerifyOtpRequested>   (_onVerifyOtp);
    on<ResetPasswordRequested>(_onResetPassword);
  }

  Future<void> _onLogin(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    await Future.delayed(const Duration(seconds: 1)); // simulate API
    // TODO: replace with: final result = await _repo.login(...)
    // result.fold(
    //   (failure) => emit(AuthError(message: failure.message)),
    //   (user)    => emit(AuthAuthenticated(user: user)),
    // );
    emit(AuthAuthenticated(
      user: UserModel(
        id: 1, name: 'Admin User',
        email: event.email, phone: '+92-300-0000000',
        role: event.role, schoolName: 'Bright Future School',
        isActive: true,
        accessToken:  'mock_access_token',
        refreshToken: 'mock_refresh_token',
      ),
    ));
  }

  Future<void> _onLogout(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    // TODO: await _storage.clearTokens();
    await Future.delayed(const Duration(milliseconds: 300));
    emit(AuthUnauthenticated());
  }

  Future<void> _onCheckAuth(
    CheckAuthStatus event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    // Simulate checking stored token (e.g. flutter_secure_storage)
    await Future.delayed(const Duration(milliseconds: 800));
    // TODO: replace with real token check:
    // final token = await _storage.getAccessToken();
    // if (token != null) {
    //   final user = await _repo.getStoredUser();
    //   emit(AuthAuthenticated(user: user!));
    // } else {
    //   emit(AuthUnauthenticated());
    // }
    emit(AuthUnauthenticated()); // No stored token in dev mode
  }

  Future<void> _onSendOtp(
    SendOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    await Future.delayed(const Duration(seconds: 1));
    // TODO: await _repo.sendOtp(email: event.email)
    emit(OtpSent(email: event.email));
  }

  Future<void> _onVerifyOtp(
    VerifyOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    await Future.delayed(const Duration(seconds: 1));
    // TODO: final result = await _repo.verifyOtp(...)
    emit(OtpVerified());
  }

  Future<void> _onResetPassword(
    ResetPasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    await Future.delayed(const Duration(seconds: 1));
    // TODO: final result = await _repo.resetPassword(...)
    emit(PasswordResetSuccess());
  }
}
