import '../../../core/services/api_client.dart';

class CronRepository {
  final ApiClient _apiClient;

  CronRepository({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<ApiResult<List<Map<String, dynamic>>>> getCronLogs({String? job, int limit = 10}) async {
    final qp = <String, dynamic>{'limit': limit};
    if (job != null) qp['job'] = job;
    final result = await _apiClient.get('/api/admin/cron/logs', queryParameters: qp);
    if (!result.success || result.data == null) return ApiResult.error(result.error ?? 'Gagal mengambil cron logs');
    final items = (result.data!['data'] as List<dynamic>?) ?? [];
    return ApiResult.success(items.map((e) => e as Map<String, dynamic>).toList());
  }

  Future<ApiResult<bool>> runJob(String job) async {
    final result = await _apiClient.post('/api/admin/cron/run/$job');
    if (!result.success) return ApiResult.error(result.error ?? 'Gagal menjalankan job');
    return ApiResult.success(true);
  }
}
