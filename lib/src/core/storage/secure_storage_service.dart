import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../features/auth/models/auth_tokens.dart';

class SecureStorageService {
  const SecureStorageService();

  static const _baseUrlKey = 'nuzm.base_url';
  static const _tokensKey = 'nuzm.tokens';
  static const _localeModeKey = 'nuzm.locale_mode';
  static const _onboardingSeenKey = 'nuzm.onboarding_seen';

  FlutterSecureStorage get _storage => const FlutterSecureStorage();

  Future<void> saveBaseUrl(String url) =>
      _storage.write(key: _baseUrlKey, value: url);

  Future<String?> readBaseUrl() => _storage.read(key: _baseUrlKey);

  Future<void> clearBaseUrl() => _storage.delete(key: _baseUrlKey);

  Future<void> saveLocaleMode(String value) =>
      _storage.write(key: _localeModeKey, value: value);

  Future<String?> readLocaleMode() => _storage.read(key: _localeModeKey);

  Future<void> saveOnboardingSeen(bool seen) =>
      _storage.write(key: _onboardingSeenKey, value: seen ? '1' : '0');

  Future<bool?> readOnboardingSeen() async {
    final value = await _storage.read(key: _onboardingSeenKey);
    if (value == null) {
      return null;
    }
    return value == '1';
  }

  Future<void> saveTokens(AuthTokens tokens) {
    final payload = jsonEncode(tokens.toJson());
    return _storage.write(key: _tokensKey, value: payload);
  }

  Future<AuthTokens?> readTokens() async {
    final raw = await _storage.read(key: _tokensKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }

    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      return null;
    }

    return AuthTokens.fromJson(decoded);
  }

  Future<void> clearTokens() => _storage.delete(key: _tokensKey);
}
