class WalletModel {
  final double balance;
  final double lockedBalance;
  final double availableBalance;
  final DateTime lastUpdated;

  WalletModel({
    required this.balance,
    required this.lockedBalance,
    required this.availableBalance,
    required this.lastUpdated,
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      balance: (json['balance'] as num?)?.toDouble() ?? 0.0,
      lockedBalance: (json['locked_balance'] as num?)?.toDouble() ?? 0.0,
      availableBalance: (json['available_balance'] as num?)?.toDouble() ?? 0.0,
      lastUpdated: DateTime.tryParse(json['last_updated']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'balance': balance,
      'locked_balance': lockedBalance,
      'available_balance': availableBalance,
      'last_updated': lastUpdated.toIso8601String(),
    };
  }
}
