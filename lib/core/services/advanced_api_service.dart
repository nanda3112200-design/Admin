import 'package:logger/logger.dart';
import 'api_service.dart';
import 'auth_service.dart';
import 'secure_storage_service.dart';

/// Advanced API Service dengan Auto Token Refresh
/// Secara otomatis melakukan refresh token ketika mendapat 401
class AdvancedApiService {
  final String baseUrl = 'http://IP_TERMUX:3000';
  final SecureStorageService _secureStorageService = SecureStorageService();
  final AuthService _authService = AuthService();
  final Logger _logger = Logger();
  
  // Flag untuk mencegah infinite loop refresh token
  bool _isRefreshing = false;
  
  /// GET request dengan auto refresh
  Future<ApiResponse<T>> getWithRefresh<T>(
    String endpoint, {
    Map<String, String>? headers,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    try {
      final apiService = ApiService();
      final response = await apiService.get(endpoint, headers: headers);

      if (ApiService.isSuccessResponse(response)) {
        final data = ApiService.parseJson(response);
        return ApiResponse.success(fromJson(data));
      } else if (ApiService.isUnauthorized(response)) {
        // Token expired, attempt refresh
        final refreshed = await _refreshToken();
        if (refreshed) {
          // Retry request setelah refresh
          return getWithRefresh<T>(
            endpoint,
            headers: headers,
            fromJson: fromJson,
          );
        } else {
          return ApiResponse.error('Session expired. Please login again.');
        }
      } else {
        final error = ApiService.parseJson(response);
        return ApiResponse.error(
          error['message'] ?? 'Request failed',
        );
      }
    } catch (e) {
      _logger.e('Error: $e');
      return ApiResponse.error('Error: ${e.toString()}');
    }
  }

  /// POST request dengan auto refresh
  Future<ApiResponse<T>> postWithRefresh<T>(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    try {
      final apiService = ApiService();
      final response = await apiService.post(
        endpoint,
        body: body,
        headers: headers,
      );

      if (ApiService.isSuccessResponse(response)) {
        final data = ApiService.parseJson(response);
        return ApiResponse.success(fromJson(data));
      } else if (ApiService.isUnauthorized(response)) {
        final refreshed = await _refreshToken();
        if (refreshed) {
          return postWithRefresh<T>(
            endpoint,
            body: body,
            headers: headers,
            fromJson: fromJson,
          );
        } else {
          return ApiResponse.error('Session expired. Please login again.');
        }
      } else {
        final error = ApiService.parseJson(response);
        return ApiResponse.error(error['message'] ?? 'Request failed');
      }
    } catch (e) {
      _logger.e('Error: $e');
      return ApiResponse.error('Error: ${e.toString()}');
    }
  }

  /// Refresh JWT token
  /// Hanya refresh sekali, request lainnya menunggu hasil refresh
  Future<bool> _refreshToken() async {
    if (_isRefreshing) {
      // Tunggu sampai refresh selesai
      await Future.delayed(const Duration(seconds: 2));
      return await _secureStorageService.hasToken();
    }

    _isRefreshing = true;
    try {
      _logger.i('Attempting to refresh token...');
      final result = await _authService.refreshToken();
      
      _isRefreshing = false;
      
      if (result.success) {
        _logger.i('Token refreshed successfully');
        return true;
      } else {
        _logger.e('Failed to refresh token: ${result.error}');
        // Logout jika refresh gagal
        await _authService.logout();
        return false;
      }
    } catch (e) {
      _logger.e('Error refreshing token: $e');
      _isRefreshing = false;
      return false;
    }
  }
}

/// Example penggunaan AdvancedApiService:
/// 
/// ```dart
/// class TransactionService {
///   final _apiService = AdvancedApiService();
/// 
///   Future<Transaction?> getTransaction(String id) async {
///     final response = await _apiService.getWithRefresh<Transaction>(
///       '/api/transactions/$id',
///       fromJson: (json) => Transaction.fromJson(json['data']),
///     );
/// 
///     if (response.success) {
///       return response.data;
///     } else {
///       // Handle error, potentially redirect to login
///       print('Error: ${response.error}');
///       return null;
///     }
///   }
/// }
/// ```
