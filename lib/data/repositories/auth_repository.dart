import 'dart:convert';

import '../../core/services/secure_storage_service.dart';
import '../../core/services/supabase_service.dart';
import '../models/user_model.dart';

class OtpRequestData {
  final String userId;
  final String method;
  final String destination;
  final String? message;
  final bool devMode;
  final String? otp;

  OtpRequestData({
    required this.userId,
    required this.method,
    required this.destination,
    this.message,
    this.devMode = false,
    this.otp,
  });
}

class VerifyResponse {
  final String token;
  final UserModel user;
  final String? refreshToken;

  VerifyResponse({
    required this.token,
    required this.user,
    this.refreshToken,
  });
}

class AuthRepository {
  final SecureStorageService _secureStorageService;

  AuthRepository({SecureStorageService? secureStorageService})
      : _secureStorageService = secureStorageService ?? SecureStorageService();

  Future<ApiResult<OtpRequestData>> login(
    String phoneNumber,
  ) async {
    try {
      final response = await SupabaseAuthService().sendWhatsAppOtp(
        phoneNumber,
        'login',
      );

      if (response.error != null) {
        return ApiResult.error(response.error!.message ?? 'Login gagal');
      }

      final data = response.data as Map<String, dynamic>?;
      final userId = data?['user_id']?.toString() ?? phoneNumber;

      return ApiResult.success(
        OtpRequestData(
          userId: userId,
          method: 'whatsapp',
          destination: phoneNumber,
          message: data?['message']?.toString(),
        ),
      );
    } catch (e) {
      return ApiResult.error('Login gagal: $e');
    }
  }

  Future<ApiResult<VerifyResponse>> verifyLoginOTP(
    String phoneNumber,
    String otpCode,
  ) async {
    try {
      final response = await SupabaseAuthService().verifyOtpCode(
        phoneNumber,
        otpCode,
        'login',
      );

      if (response.error != null) {
        return ApiResult.error(response.error!.message ?? 'Verifikasi OTP gagal');
      }

      final data = response.data as Map<String, dynamic>?;
      final token = data?['token']?.toString();
      final refreshToken = data?['refresh_token']?.toString();
      final userJson = data?['user'] as Map<String, dynamic>?;

      if (token == null || userJson == null) {
        return ApiResult.error('Respons verifikasi OTP tidak valid');
      }

      final user = UserModel.fromJson(userJson);
      await _saveSession(token, user, refreshToken: refreshToken);

      return ApiResult.success(
        VerifyResponse(token: token, user: user, refreshToken: refreshToken),
      );
    } catch (e) {
      return ApiResult.error('Verifikasi OTP gagal: $e');
    }
  }

  Future<ApiResult<OtpRequestData>> register(
    String fullName,
    String phoneNumber,
  ) async {
    try {
      final response = await SupabaseAuthService().sendWhatsAppOtp(
        phoneNumber,
        'register',
      );

      if (response.error != null) {
        return ApiResult.error(response.error!.message ?? 'Registrasi gagal');
      }

      final data = response.data as Map<String, dynamic>?;
      final userId = data?['user_id']?.toString() ?? phoneNumber;
      final devMode = data?['dev_mode'] as bool? ?? false;
      final otp = data?['otp']?.toString();

      return ApiResult.success(
        OtpRequestData(
          userId: userId,
          method: 'whatsapp',
          destination: phoneNumber,
          message: data?['message']?.toString(),
          devMode: devMode,
          otp: otp,
        ),
      );
    } catch (e) {
      return ApiResult.error('Registrasi gagal: $e');
    }
  }

  Future<ApiResult<VerifyResponse>> verifyRegisterOTP(
    String phoneNumber,
    String otpCode,
  ) async {
    try {
      final response = await SupabaseAuthService().verifyOtpCode(
        phoneNumber,
        otpCode,
        'register',
      );

      if (response.error != null) {
        return ApiResult.error(response.error!.message ?? 'Verifikasi OTP gagal');
      }

      final data = response.data as Map<String, dynamic>?;
      final token = data?['token']?.toString();
      final refreshToken = data?['refresh_token']?.toString();
      final userJson = data?['user'] as Map<String, dynamic>?;

      if (token == null || userJson == null) {
        return ApiResult.error('Respons verifikasi OTP tidak valid');
      }

      final user = UserModel.fromJson(userJson);
      await _saveSession(token, user, refreshToken: refreshToken);

      return ApiResult.success(
        VerifyResponse(token: token, user: user, refreshToken: refreshToken),
      );
    } catch (e) {
      return ApiResult.error('Verifikasi OTP gagal: $e');
    }
  }

  Future<ApiResult<OtpRequestData>> forgotPassword(String phoneNumber) async {
    try {
      final response = await SupabaseAuthService().sendWhatsAppOtp(
        phoneNumber,
        'forgot_password',
      );

      if (response.error != null) {
        return ApiResult.error(response.error!.message ?? 'Permintaan lupa password gagal');
      }

      final data = response.data as Map<String, dynamic>?;
      final userId = data?['user_id']?.toString() ?? phoneNumber;
      final devMode = data?['dev_mode'] as bool? ?? false;
      final otp = data?['otp']?.toString();

      return ApiResult.success(
        OtpRequestData(
          userId: userId,
          method: 'whatsapp',
          destination: phoneNumber,
          message: data?['message']?.toString(),
          devMode: devMode,
          otp: otp,
        ),
      );
    } catch (e) {
      return ApiResult.error('Permintaan lupa password gagal: $e');
    }
  }

  Future<ApiResult<String>> verifyForgotOTP(
    String phoneNumber,
    String otpCode,
  ) async {
    try {
      final response = await SupabaseAuthService().verifyOtpCode(
        phoneNumber,
        otpCode,
        'forgot_password',
      );

      if (response.error != null) {
        return ApiResult.error(response.error!.message ?? 'Verifikasi OTP gagal');
      }

      final data = response.data as Map<String, dynamic>?;
      final resetToken = data?['reset_token']?.toString();

      if (resetToken == null) {
        return ApiResult.error('Respons OTP tidak menyediakan token reset');
      }

      return ApiResult.success(resetToken);
    } catch (e) {
      return ApiResult.error('Verifikasi OTP gagal: $e');
    }
  }

  Future<ApiResult<void>> resetPassword(
    String resetToken,
    String newPassword,
    String confirmPassword,
  ) async {
    if (newPassword != confirmPassword) {
      return ApiResult.error('Password baru dan konfirmasi tidak sama');
    }

    try {
      final response = await SupabaseAuthService().client.rpc(
        'reset_password',
        params: {
          'reset_token': resetToken,
          'new_password': newPassword,
        },
      ).execute();

      if (response.error != null) {
        return ApiResult.error(response.error!.message ?? 'Reset password gagal');
      }

      return ApiResult.success(null);
    } catch (e) {
      return ApiResult.error('Reset password gagal: $e');
    }
  }

  Future<ApiResult<void>> logout() async {
    try {
      await SupabaseAuthService().logout();
      await _secureStorageService.clearAll();
      return ApiResult.success(null);
    } catch (e) {
      await _secureStorageService.clearAll();
      return ApiResult.error('Logout gagal: $e');
    }
  }

  Future<bool> hasToken() {
    return _secureStorageService.hasToken();
  }

  Future<UserModel?> getStoredUser() async {
    final userJson = await _secureStorageService.getUserJson();
    if (userJson == null || userJson.isEmpty) {
      return null;
    }

    try {
      final data = jsonDecode(userJson) as Map<String, dynamic>;
      return UserModel.fromJson(data);
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveSession(
    String token,
    UserModel user, {
    String? refreshToken,
  }) async {
    await _secureStorageService.saveToken(token);
    await _secureStorageService.saveUserId(user.id);
    await _secureStorageService.saveUserEmail(user.email);
    await _secureStorageService.saveUserJson(user.toJson());
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await _secureStorageService.saveRefreshToken(refreshToken);
    }
  }
}
