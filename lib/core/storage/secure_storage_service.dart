import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'local_storage_keys.dart';

/// Abstraction over [FlutterSecureStorage] for the sign-in tokens.
/// Tokens must never be written to Hive/normal cache — only here.
class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
    : _storage =
          storage ?? const FlutterSecureStorage(aOptions: AndroidOptions());

  final FlutterSecureStorage _storage;

  Future<void> saveAccessToken(String token) =>
      _storage.write(key: AppKeys.accessToken, value: token);

  Future<String?> getAccessToken() => _storage.read(key: AppKeys.accessToken);

  Future<void> saveRefreshToken(String token) =>
      _storage.write(key: AppKeys.refreshToken, value: token);

  Future<String?> getRefreshToken() => _storage.read(key: AppKeys.refreshToken);

  Future<void> saveCurrentUserId(String userId) =>
      _storage.write(key: AppKeys.currentUserId, value: userId);

  Future<String?> getCurrentUserId() =>
      _storage.read(key: AppKeys.currentUserId);

  Future<void> clearTokens() async {
    await _storage.delete(key: AppKeys.accessToken);
    await _storage.delete(key: AppKeys.refreshToken);
    await _storage.delete(key: AppKeys.currentUserId);
  }

  Future<bool> hasToken() async => await getAccessToken() != null;
}
