import '../models/deposit_model.dart';
import '../models/payment_method_model.dart';
import '../../core/services/api_client.dart';

class DepositRepository {
  final ApiClient _apiClient;

  DepositRepository({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<ApiResult<List<PaymentMethodModel>>> getPaymentMethods() async {
    final result = await _apiClient.get('/api/deposit/payment-methods');

    if (!result.success || result.data == null) {
      return ApiResult.error(result.error ?? 'Gagal mengambil metode pembayaran');
    }

    final data = result.data!;
    final items = (data['data'] as List<dynamic>?) ?? [];
    final methods = items
        .map((item) => PaymentMethodModel.fromJson(item as Map<String, dynamic>))
        .toList();
    return ApiResult.success(methods);
  }

  Future<ApiResult<DepositModel>> createDeposit(int amount, String paymentMethod) async {
    final result = await _apiClient.post(
      '/api/deposit/create',
      data: {
        'amount': amount.toInt(),
        'payment_method': paymentMethod,
      },
    );

    if (!result.success || result.data == null) {
      return ApiResult.error(result.error ?? 'Gagal membuat deposit');
    }

    final data = result.data!;
    final body = data['data'] as Map<String, dynamic>? ?? data;
    return ApiResult.success(DepositModel.fromJson(body));
  }

  Future<ApiResult<List<DepositModel>>> getDepositHistory({int page = 1, int limit = 10}) async {
    final result = await _apiClient.get('/api/deposit/history', queryParameters: {
      'page': page,
      'limit': limit,
    });

    if (!result.success || result.data == null) {
      return ApiResult.error(result.error ?? 'Gagal mengambil riwayat deposit');
    }

    final data = result.data!;
    final items = (data['data'] as List<dynamic>?) ?? [];
    final history = items
        .map((item) => DepositModel.fromJson(item as Map<String, dynamic>))
        .toList();
    return ApiResult.success(history);
  }
}
