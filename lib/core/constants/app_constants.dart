/// App Constants - Supabase and Backend Configuration
class AppConstants {
  // ============= Supabase Configuration (untuk user auth & realtime) =============
  static const String supabaseUrl =
      'https://ekbescwqymtqvbjmxxhu.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVrYmVzY3dxeW10cXZiam14eGh1Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODEwNTMzMDYsImV4cCI6MjA5NjYyOTMwNn0.BVPbT8M6DX0wf-7UX1ftdLNznKtgkys-_Qu5kXcLx4Q';

  // ============= Backend Node.js API (untuk semua transaksi) =============
  /// Base URL untuk Node.js backend
  /// Ganti IP_TERMUX dengan IP address Termux/Server Anda
  static const String apiUrl = 'http://IP_TERMUX:3000';

  // ============= API Endpoints =============
  static const String authLoginVerifyOtpEndpoint = '/api/auth/login/verify-otp';
  static const String authLogoutEndpoint = '/api/auth/logout';

  // ============= Storage Keys =============
  static const String jwtTokenKey = 'jwt_token';
  static const String jwtRefreshTokenKey = 'jwt_refresh_token';
  static const String userIdKey = 'user_id';
  static const String userEmailKey = 'user_email';

  // ============= Request Timeout (ms) =============
  static const int requestTimeout = 30000; // 30 seconds
  static const int connectTimeout = 15000; // 15 seconds

  // ============= Admin Note =============
  /// Untuk admin: gunakan [apiUrl] saja
  /// Tidak perlu menggunakan service role key karena sudah terhandle di backend
}
