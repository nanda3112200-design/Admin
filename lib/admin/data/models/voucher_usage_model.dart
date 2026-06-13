class VoucherUsageModel {
  final String id;
  final String userId;
  final String userName;
  final String orderId;
  final double savedAmount;
  final DateTime usedAt;

  VoucherUsageModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.orderId,
    required this.savedAmount,
    required this.usedAt,
  });

  factory VoucherUsageModel.fromJson(Map<String, dynamic> json) {
    return VoucherUsageModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      userName: json['user_name']?.toString() ?? '',
      orderId: json['order_id']?.toString() ?? '',
      savedAmount: (json['saved_amount'] as num?)?.toDouble() ?? 0.0,
      usedAt: DateTime.tryParse(json['used_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}
