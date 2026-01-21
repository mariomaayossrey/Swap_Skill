import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class BiometricStorage {
  static const _enabledKey = 'biometric_enabled';
  static const _emailKey = 'biometric_email';
  static const _userIdKey = 'biometric_user_id';
  static const _passwordKey = 'biometric_password';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<void> enable({
    required String email,
    required String userId,
    required String password,
  }) async {
    await _storage.write(key: _enabledKey, value: 'true');
    await _storage.write(key: _emailKey, value: email);
    await _storage.write(key: _userIdKey, value: userId);
    await _storage.write(key: _passwordKey, value: password);
  }

  Future<void> disable() async {
    await _storage.delete(key: _enabledKey);
    await _storage.delete(key: _emailKey);
    await _storage.delete(key: _userIdKey);
    await _storage.delete(key: _passwordKey);
  }

  Future<bool> isEnabled() async {
    final value = await _storage.read(key: _enabledKey);
    return value == 'true';
  }

  Future<Map<String, String>?> getCredentials() async {
    final email = await _storage.read(key: _emailKey);
    final password = await _storage.read(key: _passwordKey);
    final userId = await _storage.read(key: _userIdKey);

    if (email == null || password == null || userId == null) return null;

    return {
      'email': email,
      'password': password,
      'userId': userId,
    };
  }
}