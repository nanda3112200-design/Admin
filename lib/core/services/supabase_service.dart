import 'dart:convert';

import 'package:logger/logger.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/models/transaction_model.dart';
import '../../data/models/wallet_model.dart';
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

  /// Listen to authentication state changes
  Stream<AuthState> get authStateChanges {
    return _supabaseClient.auth.onAuthStateChange;
  }

  /// Listen to user data dari table profiles
  Stream<List<Map<String, dynamic>>> getUserProfileStream(String userId) {
    return _supabaseClient
        .from('profiles')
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

  /// Ambil profile user dari tabel profiles
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    final response = await _supabaseClient
        .from('profiles')
        .select()
        .eq('id', userId)
        .single()
        .execute();

    if (response.error != null) {
      _logger.e('Error fetching profile: ${response.error!.message}');
      return null;
    }

    return response.data as Map<String, dynamic>?;
  }

  /// Ambil wallet user dari tabel wallets
  Future<WalletModel?> getWallet(String userId) async {
    final response = await _supabaseClient
        .from('wallets')
        .select()
        .eq('user_id', userId)
        .single()
        .execute();

    if (response.error != null || response.data == null) {
      _logger.e('Error fetching wallet: ${response.error?.message}');
      return null;
    }

    return WalletModel.fromJson(response.data as Map<String, dynamic>);
  }

  /// Ambil list transaksi terbaru dari tabel transactions
  Future<List<TransactionModel>> getRecentTransactions(
    String userId, {
    int limit = 5,
  }) async {
    final response = await _supabaseClient
        .from('transactions')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(limit)
        .execute();

    if (response.error != null || response.data == null) {
      _logger.e('Error fetching recent transactions: ${response.error?.message}');
      return [];
    }

    final data = response.data as List<dynamic>;
    return data
        .map((item) => TransactionModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Kirim OTP WhatsApp untuk user
  Future<PostgrestResponse> sendWhatsAppOtp(
    String phone,
    String purpose, {
    String? userId,
  }) async {
    return await _supabaseClient.rpc(
      'send_whatsapp_otp',
      params: {
        'p_phone': phone,
        'p_purpose': purpose,
        'p_user_id': userId,
      },
    ).execute();
  }

  /// Verifikasi kode OTP WhatsApp
  Future<PostgrestResponse> verifyOtpCode(
    String phone,
    String otp,
    String purpose,
  ) async {
    return await _supabaseClient.rpc(
      'verify_otp_code',
      params: {
        'p_otp': otp,
        'p_phone': phone,
        'p_purpose': purpose,
      },
    ).execute();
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

  /// Create realtime subscription
  /// Contoh: subscribe ke perubahan wallet user
  RealtimeChannel createRealtimeSubscription(String channel) {
    return _supabaseClient.realtime.channel(channel);
  }

  /// Subscribe ke wallet changes
  RealtimeChannel subscribeToWalletChanges(String userId) {
    final channel = _supabaseClient.realtime.channel('wallets:$userId');

    channel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'wallets',
      filter: PostgresChangeFilter(column: 'user_id', value: userId),
      callback: (payload) {
        _logger.i('Wallet changed: ${payload.newRecord}');
      },
    ).subscribe();

    return channel;
  }
}
