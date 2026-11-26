/// Secure-storage keys (tokens, anything sensitive).
abstract final class AppKeys {
  static const String accessToken = 'access_token';

  /// Single use: every `/auth/refresh` answers a new one (keep the newest).
  static const String refreshToken = 'refresh_token';
  static const String currentUserId = 'current_user_id';
}

/// Hive cache-box keys/prefixes.
abstract final class CacheKeys {
  static const String box = 'app_cache_box';
}

/// Hive box/key for small user preferences that aren't API cache and
/// aren't sensitive (so don't belong in secure storage either) — e.g. the
/// chosen locale (`app/providers/locale_provider.dart`).
abstract final class SettingsKeys {
  static const String box = 'app_settings_box';

  static const String locale = 'locale';

  /// Browsing without an account (`guest_session_provider.dart`).
  static const String guest = 'guest';

  /// The Shop tab has been opened on this device: its dot goes.
  static const String shopSeen = 'shop_seen';

  /// The server's last word on the Shop tab (`shop.enabled`): the tab shows
  /// from the first frame instead of popping in once `/app/config` answers.
  static const String shopEnabled = 'shop_enabled';

  /// Recent Shop searches, per member (`shop_recent:u_1`, `:guest`).
  static const String shopRecent = 'shop_recent';

  /// Random id created once per install, sent as `X-Device-Id`.
  static const String deviceId = 'device_id';

  /// Set on first launch of this install — see `bootstrap.dart`.
  static const String installMarker = 'install_marker';
}
