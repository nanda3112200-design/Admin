class PaymentMethodModel {
  final String id;
  final String name;
  final double fee;
  final String description;

  PaymentMethodModel({
    required this.id,
    required this.name,
    required this.fee,
    required this.description,
  });

  factory PaymentMethodModel.fromJson(Map<String, dynamic> json) {
    return PaymentMethodModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      fee: (json['fee'] as num?)?.toDouble() ?? 0.0,
      description: json['description']?.toString() ?? '',
    );
  }
}
