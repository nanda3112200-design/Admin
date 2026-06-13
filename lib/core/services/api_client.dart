import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'secure_storage_service.dart';
import '../constants/app_constants.dart';

class ApiResult<T> {
  final bool success;
  final T? data;
  final String? message;
  final String? error;

  const ApiResult({
    required this.success,
    this.data,
    this.message,
    this.error,
  });

  factory ApiResult.success(T data, {String? message}) {
    return ApiResult(success: true, data: data, message: message);
  }

  factory ApiResult.error(String error, {String? message}) {
    return ApiResult(success: false, error: error, message: message);
  }
}

class ApiClient {
  final Dio _dio;
  final SecureStorageService _secureStorageService = SecureStorageService();
  final Logger _logger = Logger();

  ApiClient({Dio? dio}) : _dio = dio ?? Dio(BaseOptions(
          baseUrl: AppConstants.apiUrl,
          connectTimeout: const Duration(milliseconds: AppConstants.connectTimeout),
          receiveTimeout: const Duration(milliseconds: AppConstants.requestTimeout),
          sendTimeout: const Duration(milliseconds: AppConstants.requestTimeout),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        )) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          try {
            final token = await _secureStorageService.getToken();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          } catch (_) {
            // ignore secure storage errors during request header injection
          }
          _logger.i('API Request: ${options.method} ${options.uri}');
          if (options.data != null) {
            _logger.i('Request Body: ${options.data}');
          }
          handler.next(options);
        },
        onError: (DioError error, handler) {
          _logger.e('API Error: ${error.response?.statusCode} ${error.message}');
          handler.next(error);
        },
      ),
    );
  }

  Future<ApiResult<Map<String, dynamic>>> post(
    String endpoint, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.post(
        endpoint,
        data: data,
        queryParameters: queryParameters,
      );

      return _resultFromResponse(response);
    } on DioError catch (error) {
      return _handleDioError(error);
    } catch (error) {
      _logger.e('Unknown API error: $error');
      return ApiResult.error('Unknown API error');
    }
  }

  Future<ApiResult<Map<String, dynamic>>> get(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get(
        endpoint,
        queryParameters: queryParameters,
      );
      return _resultFromResponse(response);
    } on DioError catch (error) {
      return _handleDioError(error);
    } catch (error) {
      _logger.e('Unknown API error: $error');
      return ApiResult.error('Unknown API error');
    }
  }

  Future<ApiResult<Map<String, dynamic>>> put(
    String endpoint, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.put(
        endpoint,
        data: data,
        queryParameters: queryParameters,
      );
      return _resultFromResponse(response);
    } on DioError catch (error) {
      return _handleDioError(error);
    } catch (error) {
      _logger.e('Unknown API error: $error');
      return ApiResult.error('Unknown API error');
    }
  }

  Future<ApiResult<Map<String, dynamic>>> patch(
    String endpoint, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.patch(
        endpoint,
        data: data,
        queryParameters: queryParameters,
      );
      return _resultFromResponse(response);
    } on DioError catch (error) {
      return _handleDioError(error);
    } catch (error) {
      _logger.e('Unknown API error: $error');
      return ApiResult.error('Unknown API error');
    }
  }

  Future<ApiResult<Map<String, dynamic>>> delete(
    String endpoint, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.delete(
        endpoint,
        data: data,
        queryParameters: queryParameters,
      );
      return _resultFromResponse(response);
    } on DioError catch (error) {
      return _handleDioError(error);
    } catch (error) {
      _logger.e('Unknown API error: $error');
      return ApiResult.error('Unknown API error');
    }
  }

  ApiResult<Map<String, dynamic>> _resultFromResponse(Response response) {
    final body = response.data;
    if (body is Map<String, dynamic>) {
      if (response.statusCode != null && response.statusCode! >= 200 && response.statusCode! < 300) {
        return ApiResult.success(body);
      }
      return ApiResult.error(
        body['message']?.toString() ?? 'Server returned status ${response.statusCode}',
        message: body['message']?.toString(),
      );
    }

    return ApiResult.error('Invalid response format');
  }

  ApiResult<Map<String, dynamic>> _handleDioError(DioError error) {
    final responseData = error.response?.data;
    if (responseData is Map<String, dynamic>) {
      final message = responseData['message']?.toString() ?? error.message;
      return ApiResult.error(message);
    }

    return ApiResult.error(error.message);
  }
}
