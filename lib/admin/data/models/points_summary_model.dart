class PointsSummaryModel {
  final int totalPoints;
  final int expiredPoints;
  final int redeemedPoints;

  PointsSummaryModel({
    required this.totalPoints,
    required this.expiredPoints,
    required this.redeemedPoints,
  });

  factory PointsSummaryModel.fromJson(Map<String, dynamic> json) {
    return PointsSummaryModel(
      totalPoints: (json['total_points'] as num?)?.toInt() ?? 0,
      expiredPoints: (json['expired_points'] as num?)?.toInt() ?? 0,
      redeemedPoints: (json['redeemed_points'] as num?)?.toInt() ?? 0,
    );
  }
}
