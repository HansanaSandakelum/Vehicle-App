import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Saves the login SESSION (token + driver profile) in the phone's ENCRYPTED
/// storage (Android Keystore / iOS Keychain). Never use SharedPreferences
/// for tokens.
class SessionStorage {
  SessionStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const String _tokenKey = 'auth_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _driverKey = 'driver_profile';

  /// Keep a copy in memory so we don't read encrypted storage on every request.
  String? _cachedToken;

  Future<String?> readToken() async {
    if (_cachedToken != null) return _cachedToken;
    try {
      _cachedToken = await _storage.read(key: _tokenKey);
    } on PlatformException {
      // Rare: encryption keys were lost (e.g. app data restored on a new
      // phone). The saved data can't be decrypted, so start fresh.
      await clear();
    }
    return _cachedToken;
  }

  /// The driver profile is stored as a JSON string.
  Future<Map<String, dynamic>?> readDriverJson() async {
    try {
      final raw = await _storage.read(key: _driverKey);
      if (raw == null) return null;
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on PlatformException {
      return null;
    } on FormatException {
      return null;
    }
  }

  /// Always read from storage (never cached): the background GPS isolate
  /// may have refreshed it in the meantime.
  Future<String?> readRefreshToken() async {
    try {
      return await _storage.read(key: _refreshTokenKey);
    } on PlatformException {
      return null;
    }
  }

  Future<void> saveSession({
    required String token,
    String? refreshToken,
    required Map<String, dynamic> driverJson,
  }) async {
    await saveTokens(accessToken: token, refreshToken: refreshToken);
    await _storage.write(key: _driverKey, value: jsonEncode(driverJson));
  }

  /// After a token refresh: replace the tokens, keep the driver profile.
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    _cachedToken = accessToken;
    await _storage.write(key: _tokenKey, value: accessToken);
    if (refreshToken != null) {
      await _storage.write(key: _refreshTokenKey, value: refreshToken);
    }
  }

  /// Called on logout or when the server says the token is invalid (401).
  Future<void> clear() async {
    _cachedToken = null;
    try {
      await _storage.deleteAll();
    } on PlatformException {
      // Nothing else we can do; memory copy is already cleared.
    }
  }
}

/// Riverpod "provider": one shared SessionStorage for the whole app.
final sessionStorageProvider = Provider<SessionStorage>(
  (ref) => SessionStorage(),
);
