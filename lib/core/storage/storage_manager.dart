import 'dart:convert';

import 'hive_service.dart';
import 'local_storage_keys.dart';
import 'secure_storage_service.dart';

/// Composes [SecureStorageService] and [HiveService] for the operations
/// that must touch both on login/logout, so callers (a session expiring,
/// the logout use case) don't have to know the storage internals of each.
///
/// Cache entries are namespaced `user:...` (private) or `public:...`
/// (shared). Logout only wipes the `user:` prefix, so public cache
/// survives across accounts.
class StorageManager {
  StorageManager({
    required HiveService hiveService,
    required SecureStorageService secureStorageService,
  }) : _hive = hiveService,
       _secureStorage = secureStorageService;

  final HiveService _hive;
  final SecureStorageService _secureStorage;

  static const String _userCachePrefix = 'user:';

  /// [refreshToken] when the API issued one (the sample's session has none).
  Future<void> saveSession({
    required String accessToken,
    String? refreshToken,
    String? userId,
  }) async {
    await _secureStorage.saveAccessToken(accessToken);
    if (refreshToken != null) {
      await _secureStorage.saveRefreshToken(refreshToken);
    }
    if (userId != null) await _secureStorage.saveCurrentUserId(userId);
  }

  /// Clears the token and every user-scoped cache entry. Public cache is
  /// left intact. Call this on logout and when the session expires.
  Future<void> clearSession() async {
    await _secureStorage.clearTokens();
    await _hive.clearWithPrefix(CacheKeys.box, _userCachePrefix);
  }

  Future<bool> hasActiveSession() => _secureStorage.hasToken();

  static const String _profileKey = '${_userCachePrefix}profile';

  /// The member's last profile, kept so a start with no connection still
  /// shows who they are. Under the `user:` prefix: gone on sign-out, never
  /// shown to another account.
  Future<void> saveProfile(Map<String, dynamic> json) =>
      _hive.write(CacheKeys.box, _profileKey, jsonEncode(json));

  Future<Map<String, dynamic>?> readProfile() async {
    final raw = await _hive.read<String>(CacheKeys.box, _profileKey);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }
}
