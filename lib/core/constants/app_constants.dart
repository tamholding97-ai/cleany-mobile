/// General, non-environment application constants.
abstract final class AppConstants {
  static const int defaultPageSize = 20;

  /// The owner's rule: at most 4 photos in any picker (booking and
  /// support), however many the server would take.
  static const int maxPhotos = 4;

  static const Duration cacheTtlShort = Duration(minutes: 5);
  static const Duration cacheTtlMedium = Duration(minutes: 10);
  static const Duration cacheTtlLong = Duration(hours: 1);
  static const Duration cacheTtlDay = Duration(hours: 24);

  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 72;

  // Auth field limits — the API's where it defines them.
  static const int minNameLength = 2;
  static const int maxNameLength = 100;

  /// RFC 5321's practical maximum for an address.
  static const int maxEmailLength = 254;

  /// Search: typing or pasting past it stops there.
  static const int maxSearchLength = 80;
}
