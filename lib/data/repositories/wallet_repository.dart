import '../models/transaction_model.dart';
import '../models/wallet_model.dart';
import '../../core/services/api_client.dart';

class WalletRepository {
  final ApiClient _apiClient;

  WalletRepository({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<ApiResult<WalletModel>> getBalance() async {
    final result = await _apiClient.get('/api/wallet/balance');
    if (!result.success || result.data == null) {
      return ApiResult.error(result.error ?? 'Gagal mengambil saldo');
    }

    final data = result.data!;
    final body = data['data'] as Map<String, dynamic>? ?? data;

    final wallet = WalletModel.fromJson(body);
    return ApiResult.success(wallet);
  }

  Future<ApiResult<List<TransactionModel>>> getHistory({
    int page = 1,
    int limit = 10,
    String? type,
    String? status,
  }) async {
    final params = {
      'page': page,
      'limit': limit,
      if (type != null && type.isNotEmpty) 'type': type,
      if (status != null && status.isNotEmpty) 'status': status,
    };

    final result = await _apiClient.get('/api/wallet/history', queryParameters: params);
    if (!result.success || result.data == null) {
      return ApiResult.error(result.error ?? 'Gagal mengambil riwayat transaksi');
    }

    final data = result.data!;
    final items = (data['data'] as List<dynamic>?) ?? [];
    final transactions = items
        .map((item) => TransactionModel.fromJson(item as Map<String, dynamic>))
        .toList();

    return ApiResult.success(transactions);
  }
}
