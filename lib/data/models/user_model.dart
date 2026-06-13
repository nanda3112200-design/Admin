class UserModel {
  final String id;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String avatarUrl;
  final bool isVerified;
  final bool isPremium;
  final DateTime? premiumUntil;
  final int totalPoints;
  final int level;
  final double balance;
  final String kycStatus;
  final String referralCode;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.avatarUrl,
    required this.isVerified,
    required this.isPremium,
    required this.premiumUntil,
    required this.totalPoints,
    required this.level,
    required this.balance,
    required this.kycStatus,
    required this.referralCode,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    bool parseBool(dynamic value) {
      if (value is bool) return value;
      if (value is num) return value == 1;
      return value?.toString().toLowerCase() == 'true';
    }

    return UserModel(
      id: json['id']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phoneNumber: json['phone_number']?.toString() ?? '',
      avatarUrl: json['avatar_url']?.toString() ?? '',
      isVerified: parseBool(json['is_verified']),
      isPremium: parseBool(json['is_premium']),
      premiumUntil: json['premium_until'] != null
          ? DateTime.tryParse(json['premium_until'].toString())
          : null,
      totalPoints: (json['total_points'] as num?)?.toInt() ?? 0,
      level: (json['level'] as num?)?.toInt() ?? 0,
      balance: (json['balance'] as num?)?.toDouble() ?? 0.0,
      kycStatus: json['kyc_status']?.toString() ?? '',
      referralCode: json['referral_code']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'phone_number': phoneNumber,
      'avatar_url': avatarUrl,
      'is_verified': isVerified,
      'is_premium': isPremium,
      'premium_until': premiumUntil?.toIso8601String(),
      'total_points': totalPoints,
      'level': level,
      'balance': balance,
      'kyc_status': kycStatus,
      'referral_code': referralCode,
    };
  }
}
