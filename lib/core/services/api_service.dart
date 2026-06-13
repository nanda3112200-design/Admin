import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import '../constants/app_constants.dart';
import 'secure_storage_service.dart';

/// Service untuk membuat HTTP request ke Node.js backend dengan JWT token
class ApiService {
  final String baseUrl = AppConstants.apiUrl;
  final SecureStorageService _secureStorageService = SecureStorageService();
  final Logger _logger = Logger();

  /// GET request dengan JWT token di header
  Future<http.Response> get(
    String endpoint, {
    Map<String, String>? headers,
  }) async {
    try {
      final token = await _secureStorageService.getToken();
      final finalHeaders = _buildHeaders(token, headers);

      _logger.i('GET Request: $baseUrl$endpoint');

      final response = await http
          .get(
            Uri.parse('$baseUrl$endpoint'),
            headers: finalHeaders,
          )
          .timeout(
            const Duration(
                milliseconds: AppConstants.connectTimeout),
          );

      _logger.i('GET Response Status: ${response.statusCode}');
      return response;
    } catch (e) {
      _logger.e('GET Error: $e');
      rethrow;
    }
  }

  /// POST request dengan JWT token di header
  Future<http.Response> post(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    try {
      final token = await _secureStorageService.getToken();
      final finalHeaders = _buildHeaders(token, headers);

      _logger.i('POST Request: $baseUrl$endpoint');
      _logger.i('POST Body: $body');

      final response = await http
          .post(
            Uri.parse('$baseUrl$endpoint'),
            headers: finalHeaders,
            body: jsonEncode(body),
          )
          .timeout(
            const Duration(
                milliseconds: AppConstants.connectTimeout),
          );

      _logger.i('POST Response Status: ${response.statusCode}');
      return response;
    } catch (e) {
      _logger.e('POST Error: $e');
      rethrow;
    }
  }

  /// PUT request dengan JWT token di header
  Future<http.Response> put(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    try {
      final token = await _secureStorageService.getToken();
      final finalHeaders = _buildHeaders(token, headers);

      _logger.i('PUT Request: $baseUrl$endpoint');
      _logger.i('PUT Body: $body');

      final response = await http
          .put(
            Uri.parse('$baseUrl$endpoint'),
            headers: finalHeaders,
            body: jsonEncode(body),
          )
          .timeout(
            const Duration(
                milliseconds: AppConstants.connectTimeout),
          );

      _logger.i('PUT Response Status: ${response.statusCode}');
      return response;
    } catch (e) {
      _logger.e('PUT Error: $e');
      rethrow;
    }
  }

  /// DELETE request dengan JWT token di header
  Future<http.Response> delete(
    String endpoint, {
    Map<String, String>? headers,
  }) async {
    try {
      final token = await _secureStorageService.getToken();
      final finalHeaders = _buildHeaders(token, headers);

      _logger.i('DELETE Request: $baseUrl$endpoint');

      final response = await http
          .delete(
            Uri.parse('$baseUrl$endpoint'),
            headers: finalHeaders,
          )
          .timeout(
            const Duration(
                milliseconds: AppConstants.connectTimeout),
          );

      _logger.i('DELETE Response Status: ${response.statusCode}');
      return response;
    } catch (e) {
      _logger.e('DELETE Error: $e');
      rethrow;
    }
  }

  /// PATCH request dengan JWT token di header
  Future<http.Response> patch(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    try {
      final token = await _secureStorageService.getToken();
      final finalHeaders = _buildHeaders(token, headers);

      _logger.i('PATCH Request: $baseUrl$endpoint');
      _logger.i('PATCH Body: $body');

      final response = await http
          .patch(
            Uri.parse('$baseUrl$endpoint'),
            headers: finalHeaders,
            body: jsonEncode(body),
          )
          .timeout(
            const Duration(
                milliseconds: AppConstants.connectTimeout),
          );

      _logger.i('PATCH Response Status: ${response.statusCode}');
      return response;
    } catch (e) {
      _logger.e('PATCH Error: $e');
      rethrow;
    }
  }

  /// Build header dengan JWT token
  Map<String, String> _buildHeaders(String? token, Map<String, String>? customHeaders) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    // Tambahkan JWT token ke Authorization header jika ada
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    // Merge dengan custom headers
    if (customHeaders != null) {
      headers.addAll(customHeaders);
    }

    return headers;
  }

  /// Parse JSON response
  static Map<String, dynamic> parseJson(http.Response response) {
    try {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      return {'error': 'Invalid JSON response', 'raw_body': response.body};
    }
  }

  /// Check if response is success (status code 200-299)
  static bool isSuccessResponse(http.Response response) {
    return response.statusCode >= 200 && response.statusCode < 300;
  }

  /// Check if response is unauthorized (status code 401)
  static bool isUnauthorized(http.Response response) {
    return response.statusCode == 401;
  }
}
