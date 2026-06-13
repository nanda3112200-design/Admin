import '../../../core/services/api_client.dart';

class TicketRepository {
  final ApiClient _apiClient;

  TicketRepository({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<ApiResult<List<Map<String, dynamic>>>> listTickets({String? status, String? priority, int page = 1, int limit = 20}) async {
    final qp = <String, dynamic>{'page': page, 'limit': limit};
    if (status != null) qp['status'] = status;
    if (priority != null) qp['priority'] = priority;
    final result = await _apiClient.get('/api/admin/tickets', queryParameters: qp);
    if (!result.success || result.data == null) return ApiResult.error(result.error ?? 'Gagal mengambil tiket');
    final items = (result.data!['data'] as List<dynamic>?) ?? [];
    return ApiResult.success(items.map((e) => e as Map<String, dynamic>).toList());
  }

  Future<ApiResult<Map<String, dynamic>>> getTicket(String id) async {
    final result = await _apiClient.get('/api/admin/tickets/$id');
    if (!result.success || result.data == null) return ApiResult.error(result.error ?? 'Gagal mengambil detail tiket');
    final data = result.data!['data'] as Map<String, dynamic>? ?? result.data!;
    return ApiResult.success(data);
  }

  Future<ApiResult<bool>> replyTicket(String id, String message) async {
    final result = await _apiClient.post('/api/admin/tickets/$id/reply', data: {'message': message});
    if (!result.success) return ApiResult.error(result.error ?? 'Gagal mengirim balasan');
    return ApiResult.success(true);
  }

  Future<ApiResult<bool>> closeTicket(String id) async {
    final result = await _apiClient.put('/api/admin/tickets/$id/close');
    if (!result.success) return ApiResult.error(result.error ?? 'Gagal menutup tiket');
    return ApiResult.success(true);
  }

  Future<ApiResult<bool>> assignTicket(String id, String adminId) async {
    final result = await _apiClient.put('/api/admin/tickets/$id/assign', data: {'admin_id': adminId});
    if (!result.success) return ApiResult.error(result.error ?? 'Gagal assign tiket');
    return ApiResult.success(true);
  }

  Future<ApiResult<bool>> updatePriority(String id, String priority) async {
    final result = await _apiClient.put('/api/admin/tickets/$id', data: {'priority': priority});
    if (!result.success) return ApiResult.error(result.error ?? 'Gagal mengubah prioritas');
    return ApiResult.success(true);
  }
}
