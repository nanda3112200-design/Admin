import '../../core/services/api_client.dart';
import '../models/transaction_model.dart';

class TransferRepository {
  final ApiClient _apiClient;

  TransferRepository({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<ApiResult<Map<String, dynamic>>> transferUser(
    String recipientPhone,
    int amount,
    String note,
    String pin,
  ) async {
    final result = await _apiClient.post(
      '/api/transfer/user',
      data: {
        'recipient_phone': recipientPhone,
        'amount': amount.toInt(),
        'note': note,
        'pin': pin,
      },
    );

    if (!result.success || result.data == null) {
      return ApiResult.error(result.error ?? 'Gagal transfer');
    }

    return ApiResult.success(result.data!);
  }

  Future<ApiResult<List<TransactionModel>>> getTransferHistory({int page = 1, int limit = 10}) async {
    final result = await _apiClient.get('/api/transfer/history', queryParameters: {
      'page': page,
      'limit': limit,
    });

    if (!result.success || result.data == null) {
      return ApiResult.error(result.error ?? 'Gagal mengambil riwayat transfer');
    }

    final data = result.data!;
    final items = (data['data'] as List<dynamic>?) ?? [];
    final history = items
        .map((item) => TransactionModel.fromJson(item as Map<String, dynamic>))
        .toList();
    return ApiResult.success(history);
  }
}
