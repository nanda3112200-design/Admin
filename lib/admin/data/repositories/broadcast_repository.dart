import '../../../core/services/api_client.dart';

class BroadcastRepository {
  final ApiClient _apiClient;

  BroadcastRepository({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<ApiResult<List<Map<String, dynamic>>>> getBroadcasts({int page = 1, int limit = 20}) async {
    final result = await _apiClient.get('/api/admin/broadcast', queryParameters: {'page': page, 'limit': limit});
    if (!result.success || result.data == null) {
      return ApiResult.error(result.error ?? 'Gagal mengambil daftar broadcast');
    }
    final items = (result.data!['data'] as List<dynamic>?) ?? [];
    final list = items.map((e) => e as Map<String, dynamic>).toList();
    return ApiResult.success(list);
  }

  Future<ApiResult<Map<String, dynamic>>> sendBroadcast(Map<String, dynamic> payload) async {
    final result = await _apiClient.post('/api/admin/broadcast', data: payload);
    if (!result.success || result.data == null) {
      return ApiResult.error(result.error ?? 'Gagal mengirim broadcast');
    }
    return ApiResult.success(result.data!['data'] as Map<String, dynamic>);
  }
}
