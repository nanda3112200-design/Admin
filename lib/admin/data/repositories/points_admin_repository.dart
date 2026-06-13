import '../../../core/services/api_client.dart';
import '../models/points_summary_model.dart';
import '../models/user_points_model.dart';

class PointsAdminRepository {
  final ApiClient _apiClient;

  PointsAdminRepository({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<ApiResult<List<UserPointsModel>>> getPoints({String? search}) async {
    final result = await _apiClient.get('/api/admin/points', queryParameters: {
      if (search != null && search.isNotEmpty) 'search': search,
    });

    if (!result.success || result.data == null) {
      return ApiResult.error(result.error ?? 'Gagal memuat daftar poin');
    }

    final items = (result.data!['data'] as List<dynamic>?) ?? [];
    final users = items.map((item) => UserPointsModel.fromJson(item as Map<String, dynamic>)).toList();
    return ApiResult.success(users);
  }

  Future<ApiResult<UserPointsModel>> getUserPoints(String userId) async {
    final result = await _apiClient.get('/api/admin/points/$userId');
    if (!result.success || result.data == null) {
      return ApiResult.error(result.error ?? 'Gagal memuat detail poin user');
    }
    return ApiResult.success(UserPointsModel.fromJson(result.data!['data'] as Map<String, dynamic>));
  }

  Future<ApiResult<bool>> bonusPoints(String userId, int points, String note) async {
    final result = await _apiClient.post('/api/admin/points/bonus', data: {
      'user_id': userId,
      'points': points,
      'note': note,
    });
    if (!result.success) {
      return ApiResult.error(result.error ?? 'Gagal memberikan bonus poin');
    }
    return ApiResult.success(true);
  }

  Future<ApiResult<PointsSummaryModel>> getSummary() async {
    final result = await _apiClient.get('/api/admin/points/summary');
    if (!result.success || result.data == null) {
      return ApiResult.error(result.error ?? 'Gagal memuat ringkasan poin');
    }
    return ApiResult.success(PointsSummaryModel.fromJson(result.data!['data'] as Map<String, dynamic>));
  }
}
