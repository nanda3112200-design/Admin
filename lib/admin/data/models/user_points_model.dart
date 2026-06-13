class UserPointsModel {
  final String userId;
  final String name;
  final String level;
  final int totalPoints;
  final int activePoints;
  final int expiredPoints;
  final DateTime? lastEarnedAt;

  UserPointsModel({
    required this.userId,
    required this.name,
    required this.level,
    required this.totalPoints,
    required this.activePoints,
    required this.expiredPoints,
    required this.lastEarnedAt,
  });

  factory UserPointsModel.fromJson(Map<String, dynamic> json) {
    return UserPointsModel(
      userId: json['user_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      level: json['level']?.toString() ?? '',
      totalPoints: (json['total_points'] as num?)?.toInt() ?? 0,
      activePoints: (json['active_points'] as num?)?.toInt() ?? 0,
      expiredPoints: (json['expired_points'] as num?)?.toInt() ?? 0,
      lastEarnedAt: DateTime.tryParse(json['last_earned_at']?.toString() ?? ''),
    );
  }
}
