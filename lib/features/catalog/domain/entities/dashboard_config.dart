import '../../../../core/utils/reloadable.dart';

/// `appConfig`: what the dashboard controls (`api/app.php?a=config`).
class DashboardConfig implements Degradable {
  const DashboardConfig({
    required this.categories,
    required this.nextAvailable,
    required this.shop,
    this.defaultCategory,
    this.defaultType,
    this.values = const {},
    this.degraded = false,
  });

  /// `GET /app/config` couldn't be read (offline): a stand-in with the
  /// Shop and the free-times pop-up off, loaded again by the app's
  /// recovery (reconnect, resume) until the real one comes (D1).
  @override
  final bool degraded;

  /// `values`: every list the app shows, each item `{key, name, …}` in the
  /// request's language (`reviewTags`, `cancelReasons`, `declineReasons`,
  /// `propertyTypes`, `addressKinds`, `paymentMethods`…).
  final Map<String, List<Map<String, dynamic>>> values;

  /// One of [values]' lists; empty when the server sent none.
  List<Map<String, dynamic>> valuesOf(String list) => values[list] ?? const [];

  final List<CategorySetting> categories;

  /// `defaults { category, type }`: a new visitor's first choice; null
  /// when the server didn't say.
  final String? defaultCategory, defaultType;
  final NextAvailableConfig nextAvailable;
  final ShopConfig shop;

  /// `appConfig.visibleCategories()`.
  List<String> get visibleCategories => [
    for (final c in categories)
      if (c.visible) c.k,
  ];
}

class CategorySetting {
  const CategorySetting({required this.k, required this.visible});

  final String k;
  final bool visible;
}

class NextAvailableConfig {
  const NextAvailableConfig({
    this.enabled = true,
    this.when = 'open',
    this.who = 'no_upcoming',
    this.everyDays = 1,
    this.aheadDays = 3,
    this.max = 4,
  });

  /// Off: the server's config couldn't be read, or left a value out.
  static const off = NextAvailableConfig(enabled: false);

  final bool enabled;

  /// `open` (when the app opens) or `browse` (on coming back from a service).
  final String when;

  /// `all` or `no_upcoming`.
  final String who;
  final int everyDays, aheadDays;

  /// How many free times the pop-up shows.
  final int max;
}

class ShopConfig {
  const ShopConfig({this.enabled = true, this.homeBanner = true});

  final bool enabled, homeBanner;
}
