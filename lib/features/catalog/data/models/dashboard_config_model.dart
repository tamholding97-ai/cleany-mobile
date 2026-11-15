import '../../domain/entities/dashboard_config.dart';

const _everyDays = [1, 3, 7];
const _aheadDays = [3, 7, 14];

int? _parseInt(Object? v) {
  if (v == null) return null;
  final m = RegExp(r'^\s*-?\d+').firstMatch('$v');
  return m == null ? null : int.parse(m[0]!.trim());
}

/// `normShopConfig`. Reads the prototype's `home_banner` and the API's
/// `homeBanner`. No config: no Shop (nothing the server didn't say).
ShopConfig normalizeShopConfig(Map<String, dynamic>? c) => ShopConfig(
  enabled: c != null && c['enabled'] != false,
  homeBanner:
      c != null && c['home_banner'] != false && c['homeBanner'] != false,
);

/// `normalizeConfig`: the dashboard's config made safe (the prototype's
/// snake_case, or `GET /app/config`'s camelCase with `key`). Unknown or
/// repeated categories are dropped, missing ones follow in the form's
/// order. No config, or a pop-up setting left out or outside the server's
/// own `options`: no pop-up (nothing guessed).
DashboardConfig normalizeDashboardConfig(
  Map<String, dynamic>? c,
  List<String> knownCategories, {
  bool degraded = false,
}) {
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
  final options = c?['options'] is Map ? c!['options'] as Map : const {};
  List<int> allowed(String key, List<int> prototype) {
    final o = options[key];
    return o is List ? [for (final x in o) ?_parseInt(x)] : prototype;
  }

  int? one(Object? v, List<int> list) {
    final x = _parseInt(v);
    return x != null && list.contains(x) ? x : null;
  }

  final every = one(
    next['every_days'] ?? next['everyDays'],
    allowed('everyDays', _everyDays),
  );
  final ahead = one(
    next['ahead_days'] ?? next['aheadDays'],
    allowed('aheadDays', _aheadDays),
  );
  // The server's `max` (within its `options.max`); the prototype's own
  // config (snake_case, sample mode) has none: its pop-up showed 4.
  final maxRaw = _parseInt(next['max']);
  final maxOk =
      options['max'] is! List || allowed('max', const []).contains(maxRaw);
  final max = maxRaw != null && maxOk
      ? maxRaw
      : c?.containsKey('next_available') == true
      ? 4
      : null;
  final shop = c?['shop'];
  final defaults = c?['defaults'] is Map ? c!['defaults'] as Map : const {};
  final defCat = defaults['category'];
  return DashboardConfig(
    categories: cats,
    nextAvailable: n is! Map || every == null || ahead == null || max == null
        ? NextAvailableConfig.off
        : NextAvailableConfig(
            enabled: next['enabled'] != false,
            when: next['when'] == 'browse' ? 'browse' : 'open',
            who: next['who'] == 'all' ? 'all' : 'no_upcoming',
            everyDays: every,
            aheadDays: ahead,
            max: max,
          ),
    shop: normalizeShopConfig(shop is Map<String, dynamic> ? shop : null),
    defaultCategory: defCat is String && known.contains(defCat) ? defCat : null,
    values: {
      if (c?['values'] case final Map v)
        for (final e in v.entries)
          if (e.value is List)
            '${e.key}': [
              for (final x in e.value as List)
                if (x is Map) x.cast<String, dynamic>(),
            ],
    },
    defaultType: defaults['type'] is String ? defaults['type'] as String : null,
    degraded: degraded,
  );
}
