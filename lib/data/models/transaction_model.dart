class TransactionModel {
  final String id;
  final String refNumber;
  final String type;
  final String status;
  final double amount;
  final double fee;
  final double balanceBefore;
  final double balanceAfter;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;

  TransactionModel({
    required this.id,
    required this.refNumber,
    required this.type,
    required this.status,
    required this.amount,
    required this.fee,
    required this.balanceBefore,
    required this.balanceAfter,
    required this.metadata,
    required this.createdAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id']?.toString() ?? '',
      refNumber: json['ref_number']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      fee: (json['fee'] as num?)?.toDouble() ?? 0.0,
      balanceBefore: (json['balance_before'] as num?)?.toDouble() ?? 0.0,
      balanceAfter: (json['balance_after'] as num?)?.toDouble() ?? 0.0,
      metadata: (json['metadata'] as Map<String, dynamic>?) ?? {},
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ref_number': refNumber,
      'type': type,
      'status': status,
      'amount': amount,
      'fee': fee,
      'balance_before': balanceBefore,
      'balance_after': balanceAfter,
      'metadata': metadata,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
