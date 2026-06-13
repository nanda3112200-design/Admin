class DepositModel {
  final String id;
  final int amount;
  final double fee;
  final double total;
  final String status;
  final String paymentMethod;
  final String? snapUrl;
  final DateTime createdAt;

  DepositModel({
    required this.id,
    required this.amount,
    required this.fee,
    required this.total,
    required this.status,
    required this.paymentMethod,
    required this.snapUrl,
    required this.createdAt,
  });

  factory DepositModel.fromJson(Map<String, dynamic> json) {
    return DepositModel(
      id: json['id']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      fee: (json['fee'] as num?)?.toDouble() ?? 0.0,
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      status: json['status']?.toString() ?? '',
      paymentMethod: json['payment_method']?.toString() ?? '',
      snapUrl: json['snap_url']?.toString(),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}
