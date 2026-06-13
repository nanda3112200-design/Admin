class VoucherModel {
  final String id;
  final String code;
  final String name;
  final String discountType;
  final double discountValue;
  final double minTransaction;
  final double maxDiscount;
  final int maxUsage;
  final int maxUsagePerUser;
  final int usedCount;
  final DateTime startDate;
  final DateTime expiryDate;
  final String category;
  final bool isActive;

  VoucherModel({
    required this.id,
    required this.code,
    required this.name,
    required this.discountType,
    required this.discountValue,
    required this.minTransaction,
    required this.maxDiscount,
    required this.maxUsage,
    required this.maxUsagePerUser,
    required this.usedCount,
    required this.startDate,
    required this.expiryDate,
    required this.category,
    required this.isActive,
  });

  bool get isExpired => DateTime.now().isAfter(expiryDate);

  String get status {
    if (!isActive) return 'Tidak Aktif';
    if (isExpired) return 'Expired';
    if (usedCount >= maxUsage) return 'Habis';
    return 'Aktif';
  }

  factory VoucherModel.fromJson(Map<String, dynamic> json) {
    return VoucherModel(
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      discountType: json['discount_type']?.toString() ?? 'flat',
      discountValue: (json['discount_value'] as num?)?.toDouble() ?? 0.0,
      minTransaction: (json['min_transaction'] as num?)?.toDouble() ?? 0.0,
      maxDiscount: (json['max_discount'] as num?)?.toDouble() ?? 0.0,
      maxUsage: (json['max_usage'] as num?)?.toInt() ?? 0,
      maxUsagePerUser: (json['max_usage_per_user'] as num?)?.toInt() ?? 0,
      usedCount: (json['used_count'] as num?)?.toInt() ?? 0,
      startDate: DateTime.tryParse(json['start_date']?.toString() ?? '') ?? DateTime.now(),
      expiryDate: DateTime.tryParse(json['expiry_date']?.toString() ?? '') ?? DateTime.now(),
      category: json['category']?.toString() ?? 'Semua',
      isActive: json['is_active'] == true || json['is_active']?.toString() == '1',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      'discount_type': discountType,
      'discount_value': discountValue,
      'min_transaction': minTransaction,
      'max_discount': maxDiscount,
      'max_usage': maxUsage,
      'max_usage_per_user': maxUsagePerUser,
      'start_date': startDate.toIso8601String(),
      'expiry_date': expiryDate.toIso8601String(),
      'category': category,
      'is_active': isActive,
    };
  }
}
