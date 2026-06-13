import '../../../core/services/api_client.dart';
import '../models/voucher_model.dart';
import '../models/voucher_usage_model.dart';

class VoucherAdminRepository {
  final ApiClient _apiClient;

  VoucherAdminRepository({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<ApiResult<List<VoucherModel>>> getVouchers({String? status}) async {
    final result = await _apiClient.get('/api/admin/voucher', queryParameters: {
      if (status != null && status.isNotEmpty) 'status': status,
    });

    if (!result.success || result.data == null) {
      return ApiResult.error(result.error ?? 'Gagal memuat daftar voucher');
    }

    final items = (result.data!['data'] as List<dynamic>?) ?? [];
    final vouchers = items.map((item) => VoucherModel.fromJson(item as Map<String, dynamic>)).toList();
    return ApiResult.success(vouchers);
  }

  Future<ApiResult<VoucherModel>> createVoucher(VoucherModel voucher) async {
    final result = await _apiClient.post('/api/admin/voucher', data: voucher.toJson());
    if (!result.success || result.data == null) {
      return ApiResult.error(result.error ?? 'Gagal membuat voucher');
    }
    return ApiResult.success(VoucherModel.fromJson(result.data!['data'] as Map<String, dynamic>));
  }

  Future<ApiResult<VoucherModel>> updateVoucher(String id, VoucherModel voucher) async {
    final result = await _apiClient.put('/api/admin/voucher/$id', data: voucher.toJson());
    if (!result.success || result.data == null) {
      return ApiResult.error(result.error ?? 'Gagal memperbarui voucher');
    }
    return ApiResult.success(VoucherModel.fromJson(result.data!['data'] as Map<String, dynamic>));
  }

  Future<ApiResult<bool>> deleteVoucher(String id) async {
    final result = await _apiClient.delete('/api/admin/voucher/$id');
    if (!result.success) {
      return ApiResult.error(result.error ?? 'Gagal menghapus voucher');
    }
    return ApiResult.success(true);
  }

  Future<ApiResult<List<VoucherUsageModel>>> getVoucherUsages(String id) async {
    final result = await _apiClient.get('/api/admin/voucher/$id/usages');
    if (!result.success || result.data == null) {
      return ApiResult.error(result.error ?? 'Gagal memuat penggunaan voucher');
    }
    final items = (result.data!['data'] as List<dynamic>?) ?? [];
    final usages = items.map((item) => VoucherUsageModel.fromJson(item as Map<String, dynamic>)).toList();
    return ApiResult.success(usages);
  }
}
