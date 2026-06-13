import 'package:logger/logger.dart';
import '../constants/app_constants.dart';
import 'api_service.dart';
import 'secure_storage_service.dart';

/// Response model untuk API calls
class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? message;
  final String? error;

  ApiResponse({
    required this.success,
    this.data,
    this.message,
    this.error,
  });

  factory ApiResponse.success(T data, {String? message}) {
    return ApiResponse(
      success: true,
      data: data,
      message: message,
    );
  }

  factory ApiResponse.error(String error) {
    return ApiResponse(
      success: false,
      error: error,
    );
  }
}

/// Service untuk mengelola Authentication
class AuthService {
  final ApiService _apiService = ApiService();
  final SecureStorageService _secureStorageService = SecureStorageService();
  final Logger _logger = Logger();

  /// Login dengan OTP dari Node.js backend
  /// Endpoint: POST /api/auth/login/verify-otp
  /// Body: {
  ///   "phone": "62821234567",
  ///   "otp": "123456"
  /// }
  Future<ApiResponse<Map<String, dynamic>>> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    try {
      _logger.i('Verifying OTP for phone: $phone');

      final response = await _apiService.post(
        AppConstants.authLoginVerifyOtpEndpoint,
        body: {
          'phone': phone,
          'otp': otp,
        },
      );

      if (ApiService.isSuccessResponse(response)) {
        final responseData = ApiService.parseJson(response);
        _logger.i('OTP Verification Success: $responseData');

        // Extract JWT token dari response
        final token = responseData['token'] ?? responseData['access_token'];
        final userId = responseData['user_id'] ?? responseData['id'];
        final email = responseData['email'];
        final refreshToken =
            responseData['refresh_token'];

        if (token != null) {
          // Simpan token ke secure storage
          await _secureStorageService.saveToken(token);

          if (userId != null) {
            await _secureStorageService.saveUserId(userId.toString());
          }

          if (email != null) {
            await _secureStorageService.saveUserEmail(email);
          }

          if (refreshToken != null) {
            await _secureStorageService
                .saveRefreshToken(refreshToken);
          }

          return ApiResponse.success(
            responseData,
            message: 'Login berhasil',
          );
        } else {
          return ApiResponse.error(
              'Token tidak ditemukan dalam response');
        }
      } else if (ApiService.isUnauthorized(response)) {
        return ApiResponse.error('OTP tidak valid atau sudah expired');
      } else {
        final errorData = ApiService.parseJson(response);
        return ApiResponse.error(
          errorData['message'] ??
              'Gagal verifikasi OTP (${response.statusCode})',
        );
      }
    } catch (e) {
      _logger.e('Error verifying OTP: $e');
      return ApiResponse.error('Error: ${e.toString()}');
    }
  }

  /// Logout dari Node.js backend
  /// Endpoint: POST /api/auth/logout
  Future<ApiResponse<void>> logout() async {
    try {
      _logger.i('Logging out user');

      final response = await _apiService.post(
        AppConstants.authLogoutEndpoint,
      );

      if (ApiService.isSuccessResponse(response)) {
        // Hapus semua token dari secure storage
        await _secureStorageService.clearAll();
        _logger.i('Logout Success');
        return ApiResponse.success(null, message: 'Logout berhasil');
      } else {
        final errorData = ApiService.parseJson(response);
        return ApiResponse.error(
          errorData['message'] ??
              'Gagal logout (${response.statusCode})',
        );
      }
    } catch (e) {
      _logger.e('Error logging out: $e');
      // Tetap hapus token meskipun request gagal
      await _secureStorageService.clearAll();
      return ApiResponse.error('Error: ${e.toString()}');
    }
  }

  /// Check apakah user sudah login (token tersimpan)
  Future<bool> isLoggedIn() async {
    return await _secureStorageService.hasToken();
  }

  /// Ambil current JWT token
  Future<String?> getToken() async {
    return await _secureStorageService.getToken();
  }

  /// Ambil current user ID
  Future<String?> getCurrentUserId() async {
    return await _secureStorageService.getUserId();
  }

  /// Ambil current user email
  Future<String?> getCurrentUserEmail() async {
    return await _secureStorageService.getUserEmail();
  }

  /// Refresh JWT token menggunakan refresh token
  /// Tambahkan endpoint ini sesuai kebutuhan backend Anda
  Future<ApiResponse<Map<String, dynamic>>> refreshToken() async {
    try {
      _logger.i('Refreshing JWT token');

      final refreshToken =
          await _secureStorageService.getRefreshToken();

      if (refreshToken == null || refreshToken.isEmpty) {
        return ApiResponse.error('Refresh token tidak ditemukan');
      }

      final response = await _apiService.post(
        '/api/auth/refresh-token',
        body: {
          'refresh_token': refreshToken,
        },
      );

      if (ApiService.isSuccessResponse(response)) {
        final responseData = ApiService.parseJson(response);
        final newToken =
            responseData['token'] ?? responseData['access_token'];

        if (newToken != null) {
          await _secureStorageService.saveToken(newToken);
          return ApiResponse.success(responseData);
        } else {
          return ApiResponse.error('Token baru tidak ditemukan');
        }
      } else {
        return ApiResponse.error(
            'Gagal refresh token (${response.statusCode})');
      }
    } catch (e) {
      _logger.e('Error refreshing token: $e');
      return ApiResponse.error('Error: ${e.toString()}');
    }
  }
}
