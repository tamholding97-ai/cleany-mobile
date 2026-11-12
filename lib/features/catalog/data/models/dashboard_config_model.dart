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

/// `normShopConfig`.
ShopConfig normalizeShopConfig(Map<String, dynamic>? c) => ShopConfig(
  enabled: c == null || c['enabled'] != false,
  homeBanner: c == null || c['home_banner'] != false,
);

/// `normalizeConfig`: the dashboard's config made safe. Unknown or repeated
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
      if (x is! Map || !known.contains(x['k']) || seen.contains(x['k'])) {
        continue;
      }
      seen.add(x['k'] as String);
      cats.add(
        CategorySetting(k: x['k'] as String, visible: x['visible'] != false),
      );
    }
  }
  for (final k in knownCategories) {
    if (!seen.contains(k)) cats.add(CategorySetting(k: k, visible: true));
  }
  final n = c?['next_available'];
  final next = n is Map ? n : const <String, dynamic>{};
  final shop = c?['shop'];
  return DashboardConfig(
    categories: cats,
    nextAvailable: NextAvailableConfig(
      enabled: next['enabled'] != false,
      when: next['when'] == 'browse' ? 'browse' : 'open',
      who: next['who'] == 'all' ? 'all' : 'no_upcoming',
      everyDays: _one(next['every_days'], _everyDays, 1),
      aheadDays: _one(next['ahead_days'], _aheadDays, 3),
    ),
    shop: normalizeShopConfig(shop is Map<String, dynamic> ? shop : null),
  );
}
