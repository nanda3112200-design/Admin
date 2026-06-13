class LevelConfigModel {
  final String level;
  final double minTransaction;
  final double cashbackPercent;
  final double maxCashback;
  final double multiplier;

  LevelConfigModel({
    required this.level,
    required this.minTransaction,
    required this.cashbackPercent,
    required this.maxCashback,
    required this.multiplier,
  });

  factory LevelConfigModel.fromJson(Map<String, dynamic> json) {
    return LevelConfigModel(
      level: json['level']?.toString() ?? '',
      minTransaction: (json['min_transaction'] as num?)?.toDouble() ?? 0.0,
      cashbackPercent: (json['cashback_percent'] as num?)?.toDouble() ?? 0.0,
      maxCashback: (json['max_cashback'] as num?)?.toDouble() ?? 0.0,
      multiplier: (json['multiplier'] as num?)?.toDouble() ?? 1.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'level': level,
      'min_transaction': minTransaction,
      'cashback_percent': cashbackPercent,
      'max_cashback': maxCashback,
      'multiplier': multiplier,
    };
  }
}
