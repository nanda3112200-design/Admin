import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'app_constants.dart';

/// Service untuk mengelola JWT Token di Secure Storage
class SecureStorageService {
  static const _storage = FlutterSecureStorage();

  /// Simpan JWT token ke secure storage
  Future<void> saveToken(String token) async {
    await _storage.write(
      key: AppConstants.jwtTokenKey,
      value: token,
    );
  }

  /// Ambil JWT token dari secure storage
  Future<String?> getToken() async {
    return await _storage.read(key: AppConstants.jwtTokenKey);
  }

  /// Simpan refresh token ke secure storage
  Future<void> saveRefreshToken(String token) async {
    await _storage.write(
      key: AppConstants.jwtRefreshTokenKey,
      value: token,
    );
  }

  /// Ambil refresh token dari secure storage
  Future<String?> getRefreshToken() async {
    return await _storage.read(key: AppConstants.jwtRefreshTokenKey);
  }

  /// Simpan user ID ke secure storage
  Future<void> saveUserId(String userId) async {
    await _storage.write(
      key: AppConstants.userIdKey,
      value: userId,
    );
  }

  /// Ambil user ID dari secure storage
  Future<String?> getUserId() async {
    return await _storage.read(key: AppConstants.userIdKey);
  }

  /// Simpan user email ke secure storage
  Future<void> saveUserEmail(String email) async {
    await _storage.write(
      key: AppConstants.userEmailKey,
      value: email,
    );
  }

  /// Ambil user email dari secure storage
  Future<String?> getUserEmail() async {
    return await _storage.read(key: AppConstants.userEmailKey);
  }

  /// Simpan user JSON object
  Future<void> saveUserJson(Map<String, dynamic> userJson) async {
    await _storage.write(
      key: AppConstants.userJsonKey,
      value: jsonEncode(userJson),
    );
  }

  /// Ambil user JSON object string
  Future<String?> getUserJson() async {
    return await _storage.read(key: AppConstants.userJsonKey);
  }

  /// Hapus semua token dan user data (untuk logout)
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }

  /// Hapus JWT token saja
  Future<void> clearToken() async {
    await _storage.delete(key: AppConstants.jwtTokenKey);
  }

  /// Check apakah token sudah tersimpan
  Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}
