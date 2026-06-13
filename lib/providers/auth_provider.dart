import 'package:flutter/foundation.dart';

import '../core/services/secure_storage_service.dart';
import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';

abstract class AuthState {}

class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}
class AuthAuthenticated extends AuthState {
  final UserModel user;

  AuthAuthenticated(this.user);
}

enum AuthOtpFlow {
  login,
  register,
  forgotPassword,
}

class AuthOTPRequired extends AuthState {
  final String userId;
  final String method;
  final String destination;
  final AuthOtpFlow flow;
  final Map<String, dynamic>? resendPayload;

  AuthOTPRequired({
    required this.userId,
    required this.method,
    required this.destination,
    required this.flow,
    this.resendPayload,
  });
}

class AuthError extends AuthState {
  final String message;

  AuthError(this.message);
}

class AuthUnauthenticated extends AuthState {}

class StateNotifier<T> extends ChangeNotifier {
  T _state;

  StateNotifier(this._state);

  T get state => _state;

  set state(T value) {
    _state = value;
    notifyListeners();
  }
}

class AuthProvider extends StateNotifier<AuthState> {
  final AuthRepository _repository;
  final SecureStorageService _secureStorageService;
  UserModel? _user;

  AuthProvider({AuthRepository? repository, SecureStorageService? secureStorageService})
      : _repository = repository ?? AuthRepository(),
        _secureStorageService = secureStorageService ?? SecureStorageService(),
        super(AuthInitial()) {
    _loadStoredUser();
  }

  UserModel? get currentUser => _user;

  bool get isAuthenticated => state is AuthAuthenticated;

  Future<void> _loadStoredUser() async {
    state = AuthLoading();
    try {
      if (await _repository.hasToken()) {
        final storedUser = await _repository.getStoredUser();
        if (storedUser != null) {
          _user = storedUser;
          state = AuthAuthenticated(storedUser);
          return;
        }
      }

      state = AuthUnauthenticated();
    } catch (_) {
      state = AuthUnauthenticated();
    }
  }

  Future<ApiResult<OtpRequestData>> login(
    String phoneNumber,
  ) async {
    state = AuthLoading();
    final result = await _repository.login(phoneNumber);

    if (result.success && result.data != null) {
      state = AuthOTPRequired(
        userId: result.data!.userId,
        method: result.data!.method,
        destination: result.data!.destination,
        flow: AuthOtpFlow.login,
        resendPayload: {
          'phone_number': phoneNumber,
        },
      );
      return result;
    }

    state = AuthError(result.error ?? 'Login gagal');
    return result;
  }

  Future<ApiResult<VerifyResponse>> verifyLoginOTP(
    String phoneNumber,
    String otpCode,
  ) async {
    state = AuthLoading();
    final result = await _repository.verifyLoginOTP(phoneNumber, otpCode);

    if (result.success && result.data != null) {
      _user = result.data!.user;
      state = AuthAuthenticated(result.data!.user);
      return result;
    }

    state = AuthError(result.error ?? 'Verifikasi OTP gagal');
    return result;
  }

  Future<ApiResult<OtpRequestData>> register(
    String fullName,
    String phoneNumber,
  ) async {
    state = AuthLoading();
    final result = await _repository.register(fullName, phoneNumber);

    if (result.success && result.data != null) {
      state = AuthOTPRequired(
        userId: result.data!.userId,
        method: result.data!.method,
        destination: result.data!.destination,
        flow: AuthOtpFlow.register,
        resendPayload: {
          'full_name': fullName,
          'phone_number': phoneNumber,
        },
      );
      return result;
    }

    state = AuthError(result.error ?? 'Registrasi gagal');
    return result;
  }

  Future<ApiResult<VerifyResponse>> verifyRegisterOTP(
    String phoneNumber,
    String otpCode,
  ) async {
    state = AuthLoading();
    final result = await _repository.verifyRegisterOTP(phoneNumber, otpCode);

    if (result.success && result.data != null) {
      _user = result.data!.user;
      state = AuthAuthenticated(result.data!.user);
      return result;
    }

    state = AuthError(result.error ?? 'Verifikasi OTP gagal');
    return result;
  }

  Future<ApiResult<OtpRequestData>> forgotPassword(String phoneNumber) async {
    state = AuthLoading();
    final result = await _repository.forgotPassword(phoneNumber);

    if (result.success && result.data != null) {
      state = AuthOTPRequired(
        userId: result.data!.userId,
        method: result.data!.method,
        destination: result.data!.destination,
        flow: AuthOtpFlow.forgotPassword,
        resendPayload: {
          'phone_number': phoneNumber,
        },
      );
      return result;
    }

    state = AuthError(result.error ?? 'Permintaan lupa password gagal');
    return result;
  }

  Future<ApiResult<String>> verifyForgotOTP(
    String phoneNumber,
    String otpCode,
  ) async {
    state = AuthLoading();
    final result = await _repository.verifyForgotOTP(phoneNumber, otpCode);

    if (result.success && result.data != null) {
      state = AuthUnauthenticated();
      return result;
    }

    state = AuthError(result.error ?? 'Verifikasi OTP gagal');
    return result;
  }

  Future<ApiResult<void>> resetPassword(
    String resetToken,
    String newPassword,
    String confirmPassword,
  ) async {
    state = AuthLoading();
    final result = await _repository.resetPassword(resetToken, newPassword, confirmPassword);

    if (result.success) {
      state = AuthUnauthenticated();
      return result;
    }

    state = AuthError(result.error ?? 'Reset password gagal');
    return result;
  }

  Future<ApiResult<OtpRequestData>> resendOtp() async {
    if (state is! AuthOTPRequired) {
      return ApiResult.error('Tidak ada flow OTP aktif');
    }

    final current = state as AuthOTPRequired;
    final payload = current.resendPayload;
    if (payload == null) {
      return ApiResult.error('Payload resend tidak tersedia');
    }

    state = AuthLoading();
    ApiResult<OtpRequestData> result;

    switch (current.flow) {
      case AuthOtpFlow.login:
        result = await _repository.login(
          payload['phone_number']?.toString() ?? '',
        );
        break;
      case AuthOtpFlow.register:
        result = await _repository.register(
          payload['full_name']?.toString() ?? '',
          payload['phone_number']?.toString() ?? '',
        );
        break;
      case AuthOtpFlow.forgotPassword:
        result = await _repository.forgotPassword(
          payload['phone_number']?.toString() ?? '',
        );
        break;
    }

    if (result.success && result.data != null) {
      state = AuthOTPRequired(
        userId: result.data!.userId,
        method: result.data!.method,
        destination: result.data!.destination,
        flow: current.flow,
        resendPayload: payload,
      );
      return result;
    }

    state = AuthError(result.error ?? 'Gagal mengirim ulang OTP');
    return result;
  }

  Future<ApiResult<void>> logout() async {
    state = AuthLoading();
    final result = await _repository.logout();

    _user = null;
    state = AuthUnauthenticated();
    return result;
  }
}
