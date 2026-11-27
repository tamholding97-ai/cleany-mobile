import '../../../../core/network/api_result.dart';
import '../../../../core/network/paged.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/utils/i18n.dart';
import '../../domain/entities/catalog.dart';
import '../../domain/entities/catalog_entities.dart';
import '../../domain/entities/dashboard_config.dart';
import '../../domain/entities/kit_entities.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../../../booking/domain/kit/booking_kit.dart' show BK;
import '../datasources/catalog_remote_data_source.dart';
import '../models/dashboard_config_model.dart';

/// The API answers in the request's language only: both sides of a
/// [Bilingual] carry it (a language switch loads the catalogue again).
Bilingual _bi(Object? s) => Bilingual('${s ?? ''}', '${s ?? ''}');

int? _int(Object? v) => v is num ? v.round() : int.tryParse('${v ?? ''}');

double? _num(Object? v) => v is num ? v.toDouble() : double.tryParse('$v');

Map<String, dynamic> _map(Object? v) =>
    v is Map ? v.cast<String, dynamic>() : const <String, dynamic>{};

List<dynamic> _list(Object? v) => v is List ? v : const [];

String? _str(Object? v) {
  final s = v?.toString().trim() ?? '';
  return s.isEmpty ? null : s;
}

/// A `{small, medium, large}` photo's URL, the largest first; null when
/// the API has none.
String? _photoUrl(Object? v) {
  final m = _map(v);
  for (final size in const ['large', 'medium', 'small']) {
    final url = _str(m[size]);
    if (url != null && url.startsWith('http')) return url;
  }
  return null;
}

/// An icon name the app can draw, or null.
String? _icon(Object? v) {
  final s = _str(v);
  return s != null && AppIcon.fromName(s) != null ? s : null;
}

/// `#3E7C6B` → ARGB.
int? _hex(Object? v) {
  final s = '${v ?? ''}'.replaceFirst('#', '');
  if (s.length != 6) return null;
  final n = int.tryParse(s, radix: 16);
  return n == null ? null : 0xFF000000 | n;
}

/// A darker shade of [argb], for a mark's gradient.
int _darker(int argb) {
  int ch(int shift) => (((argb >> shift) & 0xFF) * 0.62).round();
  return 0xFF000000 | ch(16) << 16 | ch(8) << 8 | ch(0);
}

const _dowIndex = {
  'sun': 0,
  'mon': 1,
  'tue': 2,
  'wed': 3,
  'thu': 4,
  'fri': 5,
  'sat': 6,
};

/// The catalogue from the Cleany API only (`GET /catalog?include=types,
/// providers`, `/companies`, `/companies/{id}`, `/booking/form`,
/// `/availability`), mapped onto the app's [Catalog]. Nothing comes from
/// the sample: categories, families, types, Cleany's services, quoted
/// categories, companies with their badges and numbers, windows, policy
/// and the booking form are the API's. What the API has no field for is
/// left out (no invented text or photo); a neutral icon or tint stands in
/// where a picture is missing (styling only).
class ApiCatalogRepository implements CatalogRepository {
  ApiCatalogRepository(this._remote, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  final CatalogRemoteDataSource _remote;
  final DateTime Function() _now;

  /// The categories the last catalogue had, for [getDashboardConfig].
  List<String>? _keys;

  /// The last `GET /catalog`, for the morning discount's days.
  Map<String, dynamic>? _root;

  /// One `GET /catalog` shared by everyone asking at the same time (it
  /// was fetched three times at start).
  Future<Map<String, dynamic>>? _rootLoad;

  Future<Map<String, dynamic>> _rootOf({bool fresh = false}) {
    if (!fresh && _root != null) return Future.value(_root);
    final pending = _rootLoad;
    if (pending != null) return pending;
    final load = _remote.catalog().then((r) => _root = r);
    _rootLoad = load;
    load.whenComplete(() {
      if (identical(_rootLoad, load)) _rootLoad = null;
    }).ignore();
    return load;
  }

  Future<ApiResult<T>> _guard<T>(Future<T> Function() call) async {
    try {
      return ApiResult.success(await call());
    } on AppException catch (e) {
      return ApiResult.error(e);
    } catch (e) {
      return ApiResult.error(UnknownException(e.toString()));
    }
  }

  @override
  Future<ApiResult<Catalog>> getCatalog() => _guard(() async {
    final results = await Future.wait([
      _rootOf(fresh: true),
      _remote.allCompanies().then<Object>((x) => x),
      _remote.bookingForm(),
    ]);
    final root = results[0] as Map<String, dynamic>;
    final listed = (results[1] as List).cast<Map<String, dynamic>>();
    final form = results[2] as Map<String, dynamic>;
    final details = detailsOf(root);
    // A company's own page (`about`, `website`, badges…); one failing just
    // leaves them out. Cleany's own company has one too.
    final cleanyId = cleanyIdOf(details);
    final pages = await Future.wait([
      for (final id in [for (final c in listed) '${c['id']}', ?cleanyId])
        _remote
            .company(id)
            .then<Map<String, dynamic>?>((x) => x)
            .catchError((Object _) => null),
    ]);
    _keys = [for (final c in _list(root['categories'])) '${_map(c)['key']}'];
    _root = root;
    final catalog = buildCatalog(
      root: root,
      details: details,
      companies: listed,
      companyPages: pages.take(listed.length).toList(),
      cleanyPage: cleanyId == null ? null : pages.last,
      now: _now(),
    );
    BK.useServerKit(
      form: form,
      catalog: root,
      rates: catalog.cleany.typeRates ?? const {},
    );
    return catalog;
  });

  /// `GET /app/config`. When it can't be read: every category the API
  /// has visible, and nothing the server didn't say (no Shop, no
  /// free-times pop-up, no default service), marked [DashboardConfig.degraded]
  /// so the app's recovery reads it again (D1: the Shop never came back
  /// after an offline start).
  @override
  Future<ApiResult<DashboardConfig>> getDashboardConfig() async {
    var keys = _keys;
    if (keys == null) {
      final root = await _guard(_remote.catalog);
      keys = [
        for (final c in _list(root.dataOrNull?['categories']))
          '${_map(c)['key']}',
      ];
    }
    final config = await _guard(_remote.appConfig);
    final data = config.dataOrNull;
    return ApiResult.success(
      normalizeDashboardConfig(data, keys, degraded: data == null),
    );
  }

  /// `GET /companies/{id}/reviews`: the published ones, newest first.
  /// Cleany's own team has no reviews endpoint: none.
  @override
  Future<ApiResult<Paged<CompanyReview>>> getReviews(
    String companyId, {
    int page = 1,
    int pageSize = 20,
  }) async {
    if (Catalog.isCleany(companyId)) {
      return ApiResult.success(
        Paged(items: const [], total: 0, page: page, hasMore: false),
      );
    }
    return _guard(() async {
      final json = await _remote.companyReviews(
        companyId,
        page: page,
        pageSize: pageSize,
      );
      final items = companyReviewsFromJson(json);
      final at = _int(json['page']) ?? page;
      final pages = _int(json['pages']);
      final total = _int(json['total']) ?? items.length;
      return Paged(
        items: items,
        total: total,
        page: at,
        hasMore: pages != null ? at < pages : at * pageSize < total,
      );
    });
  }

  @override
  Future<ApiResult<List<FreeWindow>>> getNextWindows({
    required String category,
    String? type,
    String providerId = 'cleany',
    required int aheadDays,
    required int max,
  }) => _guard(() async {
    final types = type != null ? [type] : await _firstType(category);
    if (types.isEmpty) return const <FreeWindow>[];
    final json = await _remote.availability(
      companyId: Catalog.isCleany(providerId) ? null : providerId,
      types: types,
      days: aheadDays + 1,
    );
    final promo = _promoOf(await _rootOf());
    return [
      for (final n in _list(json['next']).take(max))
        FreeWindow(
          day: '${_map(n)['day']}',
          window: '${_map(n)['k']}',
          promo: promo('${_map(n)['day']}', '${_map(n)['k']}'),
          category: category,
          type: types.first,
        ),
    ];
  });

  Future<List<String>> _firstType(String category) async {
    final root = await _rootOf();
    for (final c in _list(root['categories'])) {
      if (_map(c)['key'] != category) continue;
      final t = _list(_map(c)['types']);
      if (t.isNotEmpty) return ['${_map(t.first)['key']}'];
    }
    final c = await _remote.category(category);
    final t = _list(c['types']);
    return t.isEmpty ? const [] : ['${_map(t.first)['key']}'];
  }

  /// [serviceId] is one of Cleany's hourly services: a form type key.
  @override
  Future<ApiResult<EarliestWindow?>> getEarliestWindow(String serviceId) =>
      _guard(() async {
        if (serviceId.isEmpty) return null;
        final type = serviceId;
        // As far ahead as booking goes (`booking.daysAhead`).
        final root = await _rootOf();
        final ahead = _int(_map(root['booking'])['daysAhead']);
        if (ahead == null || ahead <= 0) return null;
        final json = await _remote.availability(types: [type], days: ahead);
        final next = _list(json['next']);
        if (next.isEmpty) return null;
        final n = _map(next.first);
        return EarliestWindow(day: '${n['day']}', window: '${n['k']}');
      });

  /// The morning discount's days and window, from `discounts.morning`.
  static bool Function(String day, String window) _promoOf(
    Map<String, dynamic> root,
  ) {
    final m = _map(_map(root['discounts'])['morning']);
    final days = {for (final d in _list(m['days'])) '$d'};
    // No window or no percentage: no offer to show.
    final w = (_int(m['pct']) ?? 0) > 0 ? _str(m['window']) : null;
    const dows = ['sun', 'mon', 'tue', 'wed', 'thu', 'fri', 'sat'];
    return (day, window) {
      final d = DateTime.tryParse(day);
      return d != null &&
          w != null &&
          window == w &&
          days.contains(dows[d.weekday % 7]);
    };
  }
}

/// `GET /catalog?include=types,providers`' categories as the per-category
/// replies (`{category, types, providers}`).
List<Map<String, dynamic>> detailsOf(Map<String, dynamic> root) => [
  for (final c in _list(root['categories']))
    <String, dynamic>{
      'category': _map(c),
      'types': _list(_map(c)['types']),
      'providers': _list(_map(c)['providers']),
    },
];

/// Cleany's own company id (`company.kind == cleany` among the providers).
String? cleanyIdOf(List<Map<String, dynamic>> details) {
  for (final d in details) {
    for (final pr in _list(d['providers'])) {
      final co = _map(_map(pr)['company']);
      if (co['kind'] == 'cleany') return _str(co['id']);
    }
  }
  return null;
}

/// Builds the [Catalog] from the API's replies only. Public for the tests.
/// [details] are the categories with their `types` and `providers`
/// ([detailsOf] when the catalogue was read with `include`).
Catalog buildCatalog({
  required Map<String, dynamic> root,
  List<Map<String, dynamic>>? details,
  required List<Map<String, dynamic>> companies,
  List<Map<String, dynamic>?> companyPages = const [],
  Map<String, dynamic>? cleanyPage,
  List<Map<String, dynamic>?> companyRatings = const [],
  required DateTime now,
}) {
  final booking = _map(root['booking']);
  final policy = _map(booking['policy']);
  final discounts = _map(root['discounts']);
  final cats = [for (final c in _list(root['categories'])) _map(c)];
  final detail = details == null || details.isEmpty ? detailsOf(root) : details;

  // Who offers which form type, at which hourly price.
  final offered = <String, Set<String>>{};
  final rates = <String, Map<String, int>>{};
  final materials = <String, int>{};
  // Cleany's own service per form type (its name, description, photo).
  final cleanySvc = <String, Map<String, dynamic>>{};
  Map<String, dynamic> cleanyRow = const {};
  for (final d in detail) {
    for (final pr in _list(d['providers'])) {
      final p = _map(pr);
      final co = _map(p['company']);
      final id = co['kind'] == 'cleany' ? 'cleany' : '${co['id']}';
      if (id == 'cleany') cleanyRow = co;
      final m = _int(p['materialsPerHour']);
      if (m != null) materials[id] = m;
      for (final sv in _list(p['services'])) {
        final s = _map(sv);
        final k = '${s['typeKey']}';
        offered.putIfAbsent(id, () => {}).add(k);
        if (id == 'cleany') cleanySvc[k] = s;
        final price = _int(s['price']);
        if (s['priceType'] == 'hourly' && price != null) {
          rates.putIfAbsent(id, () => {})[k] = price;
        }
      }
    }
  }
  final cleanyRates = rates['cleany'] ?? const <String, int>{};

  // The form's categories and types, in the API's order.
  final kitCategories = <KitCategory>[
    for (final (i, c) in cats.indexed)
      KitCategory(
        k: '${c['key']}',
        family: '${c['family'] ?? ''}',
        name: _bi(c['name']),
        desc: _bi(c['description']),
        look: _lookOf(c),
        // The companies offering it besides Cleany (`providers`).
        partnerCount: c['providers'] is List
            ? [
                for (final p in _list(c['providers']))
                  if (_map(_map(p)['company'])['kind'] != 'cleany') p,
              ].length
            : null,
        tips: [for (final t in _list(c['tips'])) ?_str(t)],
        keywords: [
          for (final t in _list(c['keywords'])) ?_str(t),
          ?_str(c['nameEn']),
          ?_str(c['nameAr']),
        ],
        types: [
          if (i < detail.length)
            for (final t in _list(detail[i]['types']))
              () {
                final k = '${_map(t)['key']}';
                return KitType(
                  k: k,
                  name: _bi(_map(t)['name']),
                  icon: _icon(_map(t)['icon']),
                  partnerOnly: !(offered['cleany']?.contains(k) ?? false),
                  estRate: _map(t)['pricing'] == 'estimate'
                      ? cleanyRates[k] ??
                            _int(_map(_map(c['lowest']))['hourly'])
                      : null,
                );
              }(),
        ],
      ),
  ];
  final catByKey = {for (final c in kitCategories) c.k: c};
  final typeJson = <String, Map<String, dynamic>>{
    for (final d in detail)
      for (final t in _list(d['types'])) '${_map(t)['key']}': _map(t),
  };
  final catOfType = <String, String>{
    for (final c in kitCategories)
      for (final t in c.types) t.k: c.k,
  };

  // The Home's featured services (`featured`), in the API's order.
  final featured = [
    for (final f in _list(root['featured'])) ?_str(_map(f)['type']),
  ];
  // Each featured entry's own `photo` (the API sends one even while the
  // type has none, C37): the Home slide's picture.
  final featuredPhoto = <String, String>{
    for (final f in _list(root['featured']))
      if (_str(_map(f)['type']) case final t?)
        if (_photoUrl(_map(f)['photo']) case final u?) t: u,
  };

  // Cleany's own services: every form type Cleany offers at an hourly
  // price, the featured ones first. Name, summary, description, photo,
  // hours, team size and what's included are the API's.
  final hourly = [
    ...featured.where(cleanyRates.containsKey),
    for (final c in kitCategories)
      for (final t in c.types)
        if (cleanyRates.containsKey(t.k) && !featured.contains(t.k)) t.k,
  ];
  List<Bilingual> lines(Object? v) => [
    for (final x in _list(v)) ?(_str(x) == null ? null : _bi(x)),
  ];
  final services = <CatalogService>[
    for (final k in hourly)
      () {
        final api = cleanySvc[k] ?? const <String, dynamic>{};
        final type = typeJson[k] ?? const <String, dynamic>{};
        final look = catByKey[catOfType[k]]?.look;
        final own = _photoUrl(api['photo']) ?? _photoUrl(type['photo']);
        final photo = own ?? featuredPhoto[k];
        final name = _str(api['name']) ?? _str(type['name']) ?? k;
        final summary = _str(type['summary']);
        final desc = _str(api['description']) ?? _str(type['description']);
        final minHours = _int(type['minHours']) ?? _int(api['minHours']) ?? 0;
        return CatalogService(
          id: k,
          icon: _icon(type['icon']) ?? look?.icon ?? 'sparkle',
          img: photo ?? '',
          pos: own != null
              ? '50% 50%'
              : photo != null
              ? look?.pos ?? '50% 50%'
              : '',
          rate: cleanyRates[k] ?? 0,
          minHours: minHours,
          defaultHours: _int(type['defaultHours']) ?? minHours,
          // null in the API: none shown (0).
          recCleaners: _int(type['teamSize']) ?? 0,
          kind: '${_map(type['audience'])['key'] ?? ''}',
          name: _bi(name),
          short: _bi(summary ?? name),
          desc: desc != null ? _bi(desc) : _bi(summary ?? ''),
          included: lines(type['included']),
          excluded: lines(type['excluded']),
        );
      }(),
  ];

  // The quoted services: each category the API prices by quotation, with
  // its own name, photo and icon.
  final quoted = <QuoteService>[
    for (final c in cats)
      if (c['pricing'] == 'quote')
        () {
          final look = catByKey['${c['key']}']?.look;
          return QuoteService(
            id: '${c['key']}',
            img: look?.img,
            pos: look?.pos,
            icon: look?.icon ?? 'sparkle',
            name: _bi(c['name']),
          );
        }(),
  ];
  List<String> quotesOf(String id) => [
    for (final q in quoted)
      if (catByKey[q.id]?.types.any(
            (t) => offered[id]?.contains(t.k) ?? false,
          ) ??
          false)
        q.id,
  ];

  // The badges' names and icons, as the companies send them.
  final badges = <String, CompanyBadge>{};
  List<String> badgesOf(Map<String, dynamic> full) => [
    for (final b in _list(full['badges']))
      if (_str(_map(b)['key']) case final key?)
        () {
          badges[key] = CompanyBadge(
            icon: _icon(_map(b)['icon']) ?? 'shield',
            label: _bi(_map(b)['name'] ?? key),
          );
          return key;
        }(),
  ];

  Company companyOf(
    String id,
    Map<String, dynamic> full, {
    Map<String, dynamic>? page,
    Map<String, dynamic>? stars,
  }) {
    final color = _hex(full['color']) ?? _neutralTint;
    final since = DateTime.tryParse('${full['partnerSince'] ?? ''}');
    final cover = _photoUrl(full['cover']);
    final hours = _map(full['hours']);
    final typeRates = rates[id] ?? const <String, int>{};
    final langs = [
      for (final x in _list(full['languages'])) ?_str(_map(x)['name']),
    ];
    return Company(
      id: id,
      mark: Catalog.isCleany(id) ? 'cleany' : 'buildings',
      color: color,
      color2: _darker(color),
      coverImg: cover,
      coverPos: _str(full['coverPosition']) ?? '50% 50%',
      logo: _photoUrl(full['logo']),
      materialsRate:
          _int(page?['materialsPerHour']) ??
          _int(full['materialsPerHour']) ??
          materials[id],
      hoursLabel: [
        ?_str(hours['daysLabel']),
        if (_str(hours['from']) case final from?)
          if (_str(hours['to']) case final to?) '$from–$to',
      ].join(' · '),
      areas: [for (final a in _list(full['areas'])) ?_str(_map(a)['name'])],
      name: _bi(full['name']),
      tagline: _bi(full['tagline'] ?? ''),
      about: _bi(full['about'] ?? ''),
      rating: _num(full['rating']) ?? _num(stars?['average']) ?? 0,
      reviews: _int(full['reviewsCount']) ?? _int(stars?['count']) ?? 0,
      jobs: _int(full['jobsDone']) ?? 0,
      since: since?.year ?? 0,
      response: _int(full['responseMinutes']) ?? 0,
      languages: _bi(langs.join(', ')),
      badges: badgesOf(full),
      services: {...typeRates},
      quotes: quotesOf(id),
      offeredTypes: (offered[id] ?? const <String>{}).toList(),
      typeRates: typeRates,
      website: '${full['website'] ?? ''}',
      promoText: _str(full['promo']),
    );
  }

  final cleany = companyOf('cleany', {
    ...cleanyRow,
    ..._map(cleanyPage?['company']),
  }, page: cleanyPage);

  final partners = <Company>[];
  final listing = <CompanyListing>[];
  for (final (i, c) in companies.indexed) {
    final id = '${c['id']}';
    if (c['kind'] == 'cleany') continue;
    final page = i < companyPages.length ? companyPages[i] : null;
    final full = {...c, ..._map(page?['company'])};
    final since = DateTime.tryParse('${full['partnerSince'] ?? ''}');
    partners.add(
      companyOf(
        id,
        full,
        page: page,
        stars: i < companyRatings.length ? companyRatings[i] : null,
      ),
    );
    listing.add(
      CompanyListing(
        id: id,
        // The server's order (premium and featured first) is kept.
        level: companies.length - i,
        featured: full['featured'] == true,
        maxServices: 0,
        partnerDays: since == null ? 0 : now.difference(since).inDays,
      ),
    );
  }

  final windows = [
    for (final w in _list(booking['windows']))
      () {
        final m = _map(w);
        final k = '${m['k'] ?? m['key']}';
        return KitWindow(
          k: k,
          name: _bi(m['name'] ?? k),
          from: '${m['from']}',
          to: '${m['to']}',
        );
      }(),
  ];

  // The groups on Categories: the API's families, each with its
  // categories; its picture and icon are its first category's.
  final groups = [
    for (final f in _list(root['families']))
      () {
        final key = '${_map(f)['key']}';
        final members = [
          for (final c in kitCategories)
            if (c.family == key) c,
        ];
        final look = members.isEmpty ? null : members.first.look;
        return CategoryGroup(
          id: key,
          icon: look?.icon ?? 'sparkle',
          tint: look?.tint ?? _neutralTint,
          img: look?.img ?? '',
          name: _bi(_map(f)['name'] ?? key),
          // No API field for a family's line: none shown.
          sub: const Bilingual('', ''),
          kit: [for (final c in members) c.k],
        );
      }(),
  ];

  final first = _map(discounts['firstBooking']);
  final morning = _map(discounts['morning']);
  return Catalog(
    services: services,
    featured: featured,
    maintenance: quoted,
    extraServices: const [],
    partnerServices: const [],
    badges: badges,
    companies: [cleany, ...partners],
    groups: [
      for (final g in groups)
        if (g.kit.isNotEmpty) g,
    ],
    kitCategories: kitCategories,
    families: {
      for (final f in _list(root['families']))
        '${_map(f)['key']}': _bi(_map(f)['name']),
    },
    // The server's times of day only: none, none offered.
    windows: windows,
    hours: KitHours(
      days: {
        for (final e in _map(booking['hours']).entries)
          e.key: [for (final x in _list(e.value)) '$x'],
      },
      // Not sent: no lead time, and no day can be booked.
      leadMinutes: _int(booking['leadMinutes']) ?? 0,
      daysAhead: _int(booking['daysAhead']) ?? 0,
    ),
    confirmNote: _bi(policy['confirmationNote'] ?? ''),
    listing: listing,
    // Only the server's values; what it has no field for stays null.
    policy: CatalogPolicy(
      maxCleaners: _int(_map(booking['estimate'])['maxWorkers']),
      maxVisitHours: _int(booking['maxVisitHours']),
      maxTypes: _int(booking['maxTypes']),
      maxTypeHours: _int(booking['maxTypeHours']),
      vatPct: vatPctOf(booking['vatRate']),
      suppliesRate: materials['cleany'],
      rescheduleMinHours: _int(policy['rescheduleMinHours']),
      freeCancelHours: _int(policy['freeCancelHours']),
      lateCancelFeePct: _int(policy['lateCancelFeePct']),
      siteVisitMinutes: _int(policy['siteVisitMinutes']),
      siteVisitFee: policy['siteVisitFee'] is num
          ? policy['siteVisitFee'] as num
          : null,
      quoteValidDays: _int(policy['quoteValidDays']),
      firstBookingPct: first['eligible'] == false ? null : _int(first['pct']),
      firstBookingCategories: [
        for (final c in _list(first['categories'])) '$c',
      ],
      morningPct: _int(morning['pct']),
      morningDays: [for (final d in _list(morning['days'])) ?_dowIndex['$d']],
      morningWindow: _str(morning['window']),
      closedDays: closedDaysOf(booking['closedDays']),
    ),
  );
}

/// `booking.vatRate`: a **percent** (`5` = 5 %, `0` today; guide §2
/// "Values"). Never read as a fraction.
num? vatPctOf(Object? v) {
  final r = _num(v);
  // 5, not 5.0, in "VAT (5%)".
  return r != null && r == r.roundToDouble() ? r.round() : r;
}

/// `booking.closedDays`: `[{day, name}]` (or plain dates) → the dates.
List<String> closedDaysOf(Object? v) => [
  for (final x in _list(v)) ?(x is Map ? _str(x['day']) : _str(x)),
];

/// A category's look from the API (`photo`, `photoPosition`, `icon`,
/// `tint`). No photo: none; no icon or tint: a neutral one (styling).
CatLook _lookOf(Map<String, dynamic> c) {
  final photo = _photoUrl(c['photo']);
  final m = _map(c['photo']);
  final medium = [
    for (final size in const ['medium', 'small', 'large'])
      if (_str(m[size]) case final u? when u.startsWith('http')) u,
  ].firstOrNull;
  return CatLook(
    img: photo,
    tile: medium,
    pos: photo != null ? _str(c['photoPosition']) ?? '50% 50%' : null,
    icon: _icon(c['icon']) ?? 'sparkle',
    tint: _hex(c['tint']) ?? _neutralTint,
  );
}

/// The tint where the API has none: styling, not data.
const _neutralTint = 0xFF7D7366;

/// `GET /companies/{id}/reviews`' `data`.
List<CompanyReview> companyReviewsFromJson(Map<String, dynamic> json) => [
  for (final (i, x) in _list(json['items']).indexed)
    () {
      final r = _map(x);
      return CompanyReview(
        id: '${r['id'] ?? i}',
        name: _bi(r['name']),
        rating: (_int(r['rating']) ?? 0).clamp(0, 5),
        at:
            DateTime.tryParse('${r['createdAt'] ?? ''}') ??
            DateTime.fromMillisecondsSinceEpoch(0),
        text: _bi(r['comment'] ?? ''),
      );
    }(),
];
