import '../../domain/entities/dashboard_config.dart';

const _everyDays = [1, 3, 7];
const _aheadDays = [3, 7, 14];

int? _parseInt(Object? v) {
  if (v == null) return null;
  final m = RegExp(r'^\s*-?\d+').firstMatch('$v');
  return m == null ? null : int.parse(m[0]!.trim());
}

int _one(Object? v, List<int> list, int fallback) {
  final n = _parseInt(v);
  return n != null && list.contains(n) ? n : fallback;
}

/// `normShopConfig`. Reads the prototype's `home_banner` and the API's
/// `homeBanner`.
ShopConfig normalizeShopConfig(Map<String, dynamic>? c) => ShopConfig(
  enabled: c == null || c['enabled'] != false,
  homeBanner:
      c == null || (c['home_banner'] != false && c['homeBanner'] != false),
);

/// `normalizeConfig`: the dashboard's config made safe (the prototype's
/// snake_case, or `GET /app/config`'s camelCase with `key`). Unknown or repeated
/// categories are dropped, missing ones follow in the form's order, and
/// anything else outside its allowed values falls back to the default.
DashboardConfig normalizeDashboardConfig(
  Map<String, dynamic>? c,
  List<String> knownCategories,
) {
  final known = knownCategories.toSet();
  final seen = <String>{};
  final cats = <CategorySetting>[];
  final raw = c?['categories'];
  if (raw is List) {
    for (final x in raw) {
      final k = x is Map ? x['k'] ?? x['key'] : null;
      if (k is! String || !known.contains(k) || seen.contains(k)) continue;
      seen.add(k);
      cats.add(CategorySetting(k: k, visible: x['visible'] != false));
    }
  }
  for (final k in knownCategories) {
    if (!seen.contains(k)) cats.add(CategorySetting(k: k, visible: true));
  }
  final n = c?['next_available'] ?? c?['nextAvailable'];
  final next = n is Map ? n : const <String, dynamic>{};
  final shop = c?['shop'];
  return DashboardConfig(
    categories: cats,
    nextAvailable: NextAvailableConfig(
      enabled: next['enabled'] != false,
      when: next['when'] == 'browse' ? 'browse' : 'open',
      who: next['who'] == 'all' ? 'all' : 'no_upcoming',
      everyDays: _one(next['every_days'] ?? next['everyDays'], _everyDays, 1),
      aheadDays: _one(next['ahead_days'] ?? next['aheadDays'], _aheadDays, 3),
    ),
    shop: normalizeShopConfig(shop is Map<String, dynamic> ? shop : null),
  );
}
