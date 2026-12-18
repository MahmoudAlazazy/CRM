import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// What the app keeps between launches: the token pair, never a password.
class StoredTokens {
  const StoredTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
    this.profile,
  });

  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;

  /// The last `/me` answer, kept so a cold start without a network still shows
  /// the right person instead of the login screen.
  final Map<String, dynamic>? profile;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'accessToken': accessToken,
        'refreshToken': refreshToken,
        'expiresAt': expiresAt.toIso8601String(),
        if (profile != null) 'profile': profile,
      };

  static StoredTokens? fromJson(Map<String, dynamic> json) {
    final String? access = json['accessToken'] as String?;
    final String? refresh = json['refreshToken'] as String?;
    if (access == null || refresh == null) return null;
    return StoredTokens(
      accessToken: access,
      refreshToken: refresh,
      expiresAt: DateTime.tryParse('${json['expiresAt']}') ?? DateTime.now(),
      profile: json['profile'] as Map<String, dynamic>?,
    );
  }
}

/// Where the token pair lives. The device implementation uses the platform
/// keystore (Keychain / EncryptedSharedPreferences), never plain preferences.
abstract interface class TokenStore {
  Future<StoredTokens?> read();
  Future<void> write(StoredTokens tokens);
  Future<void> clear();
}

class SecureTokenStore implements TokenStore {
  SecureTokenStore([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  static const String _key = 'sakna.session.v1';

  final FlutterSecureStorage _storage;

  @override
  Future<StoredTokens?> read() async {
    final String? raw = await _storage.read(key: _key);
    if (raw == null) return null;
    try {
      return StoredTokens.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      await _storage.delete(key: _key);
      return null;
    }
  }

  @override
  Future<void> write(StoredTokens tokens) =>
      _storage.write(key: _key, value: jsonEncode(tokens.toJson()));

  @override
  Future<void> clear() => _storage.delete(key: _key);
}

/// Used by tests and by the first launch before the keystore is available.
class InMemoryTokenStore implements TokenStore {
  StoredTokens? _tokens;

  @override
  Future<StoredTokens?> read() async => _tokens;

  @override
  Future<void> write(StoredTokens tokens) async => _tokens = tokens;

  @override
  Future<void> clear() async => _tokens = null;
}
