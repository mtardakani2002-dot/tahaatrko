import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';

class TokenStorage {
  static const String _tokenKey = 'auth_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userKey = 'user_data';
  static const String _expiryKey = 'token_expiry';

  final FlutterSecureStorage _storage;

  TokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  /// ذخیره توکن احراز هویت و اطلاعات کاربر
  Future<void> saveToken({
    required String token,
    required String? refreshToken,
    required AuthResponse authResponse,
  }) async {
    final expiryTime = DateTime.now().add(const Duration(days: 7)).toIso8601String();
    
    await Future.wait([
      _storage.write(key: _tokenKey, value: token),
      _storage.write(key: _refreshTokenKey, value: refreshToken ?? ''),
      _storage.write(key: _userKey, value: authResponse.user.toString()),
      _storage.write(key: _expiryKey, value: expiryTime),
    ]);
  }

  /// دریافت توکن ذخیره شده
  Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  /// دریافت توکن تازه‌سازی
  Future<String?> getRefreshToken() async {
    return await _storage.read(key: _refreshTokenKey);
  }

  /// بررسی اعتبار توکن
  Future<bool> isTokenValid() async {
    final expiryString = await _storage.read(key: _expiryKey);
    if (expiryString == null) return false;

    try {
      final expiry = DateTime.parse(expiryString);
      return DateTime.now().isBefore(expiry);
    } catch (e) {
      return false;
    }
  }

  /// حذف تمام اطلاعات ذخیره شده (خروج)
  Future<void> clearAll() async {
    await Future.wait([
      _storage.delete(key: _tokenKey),
      _storage.delete(key: _refreshTokenKey),
      _storage.delete(key: _userKey),
      _storage.delete(key: _expiryKey),
    ]);
  }

  /// دریافت مدت زمان باقی‌مانده توکن (بر حسب ثانیه)
  Future<int> getTokenRemainingTime() async {
    final expiryString = await _storage.read(key: _expiryKey);
    if (expiryString == null) return 0;

    try {
      final expiry = DateTime.parse(expiryString);
      return expiry.difference(DateTime.now()).inSeconds;
    } catch (e) {
      return 0;
    }
  }
}

/// Riverpod provider برای TokenStorage
final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage();
});
