import '../../../core/services/api_client.dart';

class ConfigRepository {
  final ApiClient _apiClient;

  ConfigRepository({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<ApiResult<Map<String, dynamic>>> getConfig() async {
    final result = await _apiClient.get('/api/admin/config');
    if (!result.success || result.data == null) {
      return ApiResult.error(result.error ?? 'Gagal mengambil konfigurasi');
    }
    final data = result.data!['data'] as Map<String, dynamic>? ?? result.data!;
    return ApiResult.success(data);
  }

  Future<ApiResult<bool>> updateConfig(Map<String, dynamic> payload) async {
    final result = await _apiClient.put('/api/admin/config', data: payload);
    if (!result.success) {
      return ApiResult.error(result.error ?? 'Gagal memperbarui konfigurasi');
    }
    return ApiResult.success(true);
  }

  Future<ApiResult<bool>> seedDefaults() async {
    final result = await _apiClient.post('/api/admin/config/seed');
    if (!result.success) {
      return ApiResult.error(result.error ?? 'Gagal seed konfigurasi');
    }
    return ApiResult.success(true);
  }
}
