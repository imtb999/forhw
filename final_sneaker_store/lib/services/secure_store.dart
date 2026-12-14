import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/user_session.dart';

/// Session token storage encrypted by the iOS Keychain / Android KeyStore.
class SecureStore {
  SecureStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _nameKey = 'session_name';
  static const _emailKey = 'session_email';
  static const _tokenKey = 'session_token';

  Future<UserSession?> readSession() async {
    final token = await _storage.read(key: _tokenKey);
    if (token == null) return null;
    return UserSession(
      name: await _storage.read(key: _nameKey) ?? '',
      email: await _storage.read(key: _emailKey) ?? '',
      token: token,
    );
  }

  Future<void> writeSession(UserSession session) async {
    await _storage.write(key: _nameKey, value: session.name);
    await _storage.write(key: _emailKey, value: session.email);
    await _storage.write(key: _tokenKey, value: session.token);
  }

  Future<void> clear() async {
    await _storage.delete(key: _nameKey);
    await _storage.delete(key: _emailKey);
    await _storage.delete(key: _tokenKey);
  }
}
