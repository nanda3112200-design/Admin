import 'package:logger/logger.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/app_constants.dart';

/// Service untuk mengelola Supabase (Auth & Realtime)
/// Gunakan ini untuk:
/// - User authentication & session management
/// - Realtime data synchronization
/// - User profile management
class SupabaseAuthService {
  static final SupabaseAuthService _instance = SupabaseAuthService._internal();
  static late SupabaseClient _supabaseClient;
  final Logger _logger = Logger();

  factory SupabaseAuthService() {
    return _instance;
  }

  SupabaseAuthService._internal();

  /// Initialize Supabase
  /// Harus dipanggil di main() sebelum runApp()
  static Future<void> initialize() async {
    try {
      await Supabase.initialize(
        url: AppConstants.supabaseUrl,
        anonKey: AppConstants.supabaseAnonKey,
      );
      _supabaseClient = Supabase.instance.client;
      _instance._logger.i('Supabase initialized successfully');
    } catch (e) {
      _instance._logger.e('Error initializing Supabase: $e');
      rethrow;
    }
  }

  /// Get Supabase client
  SupabaseClient get client => _supabaseClient;

  /// Ambil current user dari Supabase auth
  User? getCurrentUser() {
    return _supabaseClient.auth.currentUser;
  }

  /// Ambil current session
  Session? getCurrentSession() {
    return _supabaseClient.auth.currentSession;
  }

  /// Check apakah user sudah login di Supabase
  bool isLoggedIn() {
    return _supabaseClient.auth.currentUser != null;
  }

  /// Ambil user ID dari Supabase
  String? getUserId() {
    return _supabaseClient.auth.currentUser?.id;
  }

  /// Ambil user email dari Supabase
  String? getUserEmail() {
    return _supabaseClient.auth.currentUser?.email;
  }

  /// Listen to authentication state changes
  Stream<AuthState> get authStateChanges {
    return _supabaseClient.auth.onAuthStateChange;
  }

  /// Listen to user data dari table users
  /// Gunakan ini untuk real-time user profile updates
  Stream<List<Map<String, dynamic>>> getUserProfileStream(String userId) {
    return _supabaseClient
        .from('users')
        .stream(primaryKey: ['id'])
        .eq('id', userId)
        .order('updated_at');
  }

  /// Listen to realtime transactions
  /// Contoh: untuk notifikasi payment status yang berubah
  Stream<List<Map<String, dynamic>>> getTransactionsStream(String userId) {
    return _supabaseClient
        .from('transactions')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false);
  }

  /// Logout dari Supabase
  Future<void> logout() async {
    try {
      await _supabaseClient.auth.signOut();
      _logger.i('Logged out from Supabase');
    } catch (e) {
      _logger.e('Error logging out from Supabase: $e');
      rethrow;
    }
  }

  /// Get user metadata
  Map<String, dynamic>? getUserMetadata() {
    return _supabaseClient.auth.currentUser?.userMetadata;
  }

  /// Update user metadata
  Future<void> updateUserMetadata(Map<String, dynamic> metadata) async {
    try {
      await _supabaseClient.auth.updateUser(
        UserAttributes(data: metadata),
      );
      _logger.i('User metadata updated');
    } catch (e) {
      _logger.e('Error updating user metadata: $e');
      rethrow;
    }
  }

  /// Get user session access token
  /// Gunakan untuk request ke authenticated endpoints
  String? getAccessToken() {
    return _supabaseClient.auth.currentSession?.accessToken;
  }

  /// Refresh session
  Future<bool> refreshSession() async {
    try {
      final response = await _supabaseClient.auth.refreshSession();
      _logger.i('Session refreshed');
      return response.session != null;
    } catch (e) {
      _logger.e('Error refreshing session: $e');
      return false;
    }
  }

  /// Create realtime subscription
  /// Contoh: subscribe ke perubahan balance user
  RealtimeChannel createRealtimeSubscription(String channel) {
    return _supabaseClient.realtime.channel(channel);
  }

  /// Subscribe ke user balance changes
  RealtimeChannel subscribeToBalanceChanges(String userId) {
    final channel = _supabaseClient.realtime.channel(
      'user_balance:$userId',
    );
    
    channel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'user_balance',
      filter: PostgresChangeFilter(column: 'user_id', value: userId),
      callback: (payload) {
        _logger.i('Balance changed: ${payload.newRecord}');
      },
    ).subscribe();

    return channel;
  }
}
