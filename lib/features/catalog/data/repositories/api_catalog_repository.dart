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
import '../sample/sample_catalog_data.dart';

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

/// The catalogue from the Cleany API (`GET /catalog`, `/catalog/{key}`,
/// `/companies`, `/companies/{id}`, `/availability`), mapped onto the
/// prototype's [Catalog] so every screen keeps working.
///
/// What the API has no field for keeps the app's own wording (Cleany's
/// service summaries and what's included, the category groups, the badges,
/// Cleany's own page); everything that is data — categories with their
/// photos, icons and tints, services and their names, prices, companies
/// with their logos, covers, hours and areas, discounts, free times — comes
/// from the API. A photo the API has none for falls back to the app's
/// picture. Only Cleany and the API's partners are listed: none of the
/// sample's companies.
class ApiCatalogRepository implements CatalogRepository {
  ApiCatalogRepository(this._remote, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  final CatalogRemoteDataSource _remote;
  final DateTime Function() _now;

  /// The categories the last catalogue had, for [getDashboardConfig].
  List<String>? _keys;

  /// The last `GET /catalog`, for the morning discount's days.
  Map<String, dynamic>? _root;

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
      _remote.catalog(),
      _remote.allCompanies().then<Object>((x) => x),
    ]);
    final root = results[0] as Map<String, dynamic>;
    final listed = (results[1] as List).cast<Map<String, dynamic>>();
    final cats = [for (final c in _list(root['categories'])) _map(c)];
    final keys = [for (final c in cats) '${c['key']}'];
    final details = await Future.wait([
      for (final k in keys) _remote.category(k),
    ]);
    // A partner's own page has `about` and `website`; one failing just
    // leaves them out.
    final pages = await Future.wait([
      for (final c in listed)
        _remote
            .company('${c['id']}')
            .then<Map<String, dynamic>?>((x) => x)
            .catchError((Object _) => null),
    ]);
    // Each partner's rating and how many reviews (`GET .../reviews`).
    final ratings = await Future.wait([
      for (final c in listed)
        _remote
            .companyReviews('${c['id']}', pageSize: 1)
            .then<Map<String, dynamic>?>((x) => x)
            .catchError((Object _) => null),
    ]);
    _keys = keys;
    _root = root;
    final catalog = buildCatalog(
      root: root,
      details: details,
      companies: listed,
      companyPages: pages,
      companyRatings: ratings,
      now: _now(),
    );
    useServerBookingRules(catalog);
    return catalog;
  });

  /// `GET /app/config`. When it can't be read: the defaults, with every
  /// category the API switched on visible (and the Shop on).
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
    return ApiResult.success(normalizeDashboardConfig(config.dataOrNull, keys));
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
    int aheadDays = 3,
    int max = 4,
  }) => _guard(() async {
    final types = type != null ? [type] : await _firstType(category);
    if (types.isEmpty) return const <FreeWindow>[];
    final json = await _remote.availability(
      companyId: Catalog.isCleany(providerId) ? null : providerId,
      types: types,
      days: aheadDays + 1,
    );
    final promo = _promoOf(_root ??= await _remote.catalog());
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
    final c = await _remote.category(category);
    final t = _list(c['types']);
    return t.isEmpty ? const [] : ['${_map(t.first)['key']}'];
  }

  /// [serviceId] is one of Cleany's hourly services (`regular`, `deep`...).
  @override
  Future<ApiResult<EarliestWindow?>> getEarliestWindow(String serviceId) =>
      _guard(() async {
        final type = svcKit[serviceId]?.$2;
        if (type == null) return null;
        final json = await _remote.availability(types: [type], days: 14);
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

/// Builds the [Catalog] from the API's replies. Public for the tests.
Catalog buildCatalog({
  required Map<String, dynamic> root,
  required List<Map<String, dynamic>> details,
  required List<Map<String, dynamic>> companies,
  List<Map<String, dynamic>?> companyPages = const [],
  List<Map<String, dynamic>?> companyRatings = const [],
  required DateTime now,
}) {
  final booking = _map(root['booking']);
  final discounts = _map(root['discounts']);
  final cats = [for (final c in _list(root['categories'])) _map(c)];

  // Who offers which form type, at which hourly price.
  final offered = <String, Set<String>>{};
  final rates = <String, Map<String, int>>{};
  final materials = <String, int>{};
  // Cleany's own service per form type (its name, description, photo).
  final cleanySvc = <String, Map<String, dynamic>>{};
  String? cleanyName, cleanyTagline;
  int? cleanyColor;
  for (final d in details) {
    for (final pr in _list(d['providers'])) {
      final p = _map(pr);
      final co = _map(p['company']);
      final id = co['kind'] == 'cleany' ? 'cleany' : '${co['id']}';
      if (id == 'cleany') {
        cleanyName = co['name']?.toString();
        cleanyTagline = co['tagline']?.toString();
        cleanyColor = _hex(co['color']);
      }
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
        family: '${c['family'] ?? 'other'}',
        name: _bi(c['name']),
        desc: _bi(c['description']),
        look: _lookOf(c),
        types: [
          if (i < details.length)
            for (final t in _list(details[i]['types']))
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
  final catKeys = {for (final c in kitCategories) c.k};
  final catByKey = {for (final c in kitCategories) c.k: c};
  KitType? typeByKey(String? k) {
    for (final c in kitCategories) {
      for (final t in c.types) {
        if (t.k == k) return t;
      }
    }
    return null;
  }

  // Cleany's own services, only those Cleany offers now: the API's name,
  // description, photo, minimum hours and price; the app's summary and
  // what's included (no API field), and its photo when the API has none.
  final services = <CatalogService>[
    for (final s in sampleServices)
      if (svcKit[s.id] case final kit?
          when offered['cleany']?.contains(kit.$2) ?? false)
        () {
          final api = cleanySvc[kit.$2] ?? const <String, dynamic>{};
          final type = details
              .expand((d) => _list(d['types']))
              .firstWhere((t) => _map(t)['key'] == kit.$2, orElse: () => null);
          final photo = _photoUrl(api['photo']);
          final name = _str(api['name']) ?? _str(_map(type)['name']);
          final desc =
              _str(api['description']) ?? _str(_map(type)['description']);
          final minHours =
              _int(api['minHours']) ?? _int(_map(type)['minHours']);
          return CatalogService(
            id: s.id,
            icon: _icon(_map(type)['icon']) ?? s.icon,
            img: photo ?? s.img,
            pos: photo != null ? '50% 50%' : s.pos,
            // The API's rate only; none: no price shown (0).
            rate: cleanyRates[kit.$2] ?? 0,
            minHours: minHours ?? s.minHours,
            defaultHours: minHours != null && minHours > s.defaultHours
                ? minHours
                : s.defaultHours,
            recCleaners: s.recCleaners,
            kind: s.kind,
            name: name != null ? _bi(name) : s.name,
            short: name != null ? _bi(name) : s.short,
            desc: desc != null ? _bi(desc) : const Bilingual('', ''),
            // No API field for what's included: none shown (C66).
            included: const [],
            excluded: const [],
          );
        }(),
  ];

  /// A quoted service the catalogue has a category for, with the API's
  /// name (the category's, or its form type's) and the category's photo
  /// when it stands for the whole category; the app's own picture for a
  /// single form type (the API has no photo for types).
  QuoteService? quoteOf(QuoteService q) {
    final kit = quoteKit[q.id];
    final cat = kit == null ? null : catByKey[kit.$1];
    if (cat == null) return null;
    final type = typeByKey(kit!.$2);
    final whole = kit.$2 == null;
    final apiImg = whole && cat.look?.img?.startsWith('http') == true
        ? cat.look!.img
        : null;
    final name = whole ? cat.name : type?.name;
    return QuoteService(
      id: q.id,
      img: apiImg ?? q.img,
      pos: apiImg != null ? cat.look?.pos : q.pos,
      icon: type?.icon ?? (whole ? cat.look?.icon : null) ?? q.icon,
      name: name != null && name.en.isNotEmpty ? name : q.name,
    );
  }

  final base = sampleCompanies.first;
  final cleanyTypes = offered['cleany'] ?? const <String>{};
  final cleany = Company(
    id: 'cleany',
    mark: 'cleany',
    color: cleanyColor ?? base.color,
    // The API has no cover, about, badges or languages for Cleany's own
    // team: the app's.
    color2: base.color2,
    // No cover from the API for Cleany's own team: none shown.
    coverImg: null,
    coverPos: '50% 50%',
    name: cleanyName != null ? _bi(cleanyName) : base.name,
    tagline: cleanyTagline != null && cleanyTagline.isNotEmpty
        ? _bi(cleanyTagline)
        : base.tagline,
    about: const Bilingual('', ''),
    // No ratings, reviews or completed jobs in the API yet.
    rating: 0,
    reviews: 0,
    jobs: 0,
    since: 0,
    // No response time in the API: none shown.
    response: 0,
    languages: const Bilingual('', ''),
    badges: const ['inhouse'],
    materialsRate: materials['cleany'],
    services: {for (final e in svcKit.entries) e.key: ?cleanyRates[e.value.$2]},
    quotes: [
      for (final q in base.quotes)
        if (quoteKit[q] case final kit? when catKeys.contains(kit.$1)) q,
    ],
    offeredTypes: cleanyTypes.toList(),
    typeRates: cleanyRates,
  );

  final partners = <Company>[];
  final listing = <CompanyListing>[];
  for (final (i, c) in companies.indexed) {
    final id = '${c['id']}';
    final page = i < companyPages.length ? companyPages[i] : null;
    final full = {...c, ..._map(page?['company'])};
    final color = _hex(full['color']) ?? 0xFF4F6475;
    final since = DateTime.tryParse('${full['partnerSince'] ?? ''}');
    final cover = _photoUrl(full['cover']);
    final hours = _map(full['hours']);
    final typeRates = rates[id] ?? const <String, int>{};
    final stars = i < companyRatings.length ? companyRatings[i] : null;
    partners.add(
      Company(
        id: id,
        mark: 'buildings',
        color: color,
        color2: _darker(color),
        coverImg: cover,
        coverPos: '50% 50%',
        logo: _photoUrl(full['logo']),
        materialsRate: _int(page?['materialsPerHour']) ?? materials[id],
        hoursLabel: [
          ?_str(hours['daysLabel']),
          if (_str(hours['from']) case final from?)
            if (_str(hours['to']) case final to?) '$from–$to',
        ].join(' · '),
        areas: [for (final a in _list(full['areas'])) ?_str(_map(a)['name'])],
        name: _bi(full['name']),
        tagline: _bi(full['tagline']),
        about: _bi(full['about'] ?? full['tagline']),
        rating: _num(stars?['average']) ?? 0,
        reviews: _int(stars?['count']) ?? 0,
        jobs: 0,
        since: since?.year ?? 0,
        response: 0,
        languages: const Bilingual('', ''),
        badges: const [],
        services: {
          for (final e in svcKit.entries) e.key: ?typeRates[e.value.$2],
        },
        quotes: const [],
        offeredTypes: (offered[id] ?? const <String>{}).toList(),
        typeRates: typeRates,
        website: '${full['website'] ?? ''}',
      ),
    );
    listing.add(
      CompanyListing(
        id: id,
        level: 1,
        featured: false,
        maxServices: 0,
        partnerDays: since == null ? 0 : now.difference(since).inDays,
      ),
    );
  }

  final windows = [
    for (final w in _list(booking['windows']))
      () {
        final m = _map(w);
        final k = '${m['k']}';
        final known = sampleWindows.where((x) => x.k == k);
        return KitWindow(
          k: k,
          name: known.isEmpty ? _bi(k) : known.first.name,
          from: '${m['from']}',
          to: '${m['to']}',
        );
      }(),
  ];
  final first = _map(discounts['firstBooking']);
  final morning = _map(discounts['morning']);
  return Catalog(
    services: services,
    maintenance: [for (final q in sampleMaintenance) ?quoteOf(q)],
    extraServices: [for (final q in sampleExtraServices) ?quoteOf(q)],
    partnerServices: const [],
    badges: sampleBadges,
    companies: [cleany, ...partners],
    groups: [
      for (final g in sampleCategoryGroups)
        CategoryGroup(
          id: g.id,
          icon: g.icon,
          tint: g.tint,
          img: g.img,
          name: g.name,
          sub: g.sub,
          kit: [
            for (final k in g.kit)
              if (catKeys.contains(k)) k,
          ],
        ),
    ],
    kitCategories: kitCategories,
    families: sampleFamilies,
    // The server's times of day only: none, none offered.
    windows: windows,
    hours: KitHours(
      days: {
        for (final e in _map(booking['hours']).entries)
          e.key: [for (final x in _list(e.value)) '$x'],
      },
      // Left out: no lead time of the app's own (the free times are the
      // server's), and as far ahead as `GET /availability` reads (31 days).
      leadMinutes: _int(booking['leadMinutes']) ?? 0,
      daysAhead: _int(booking['daysAhead']) ?? 30,
    ),
    confirmNote: sampleConfirmNote,
    listing: listing,
    // Only the server's values; what it has no field for stays null
    // (api_rem C39/C71: team size, reschedule and cancellation hours, the
    // late fee).
    policy: CatalogPolicy(
      maxVisitHours: _int(booking['maxVisitHours']),
      maxTypes: _int(booking['maxTypes']),
      maxTypeHours: _int(booking['maxTypeHours']),
      vatPct: vatPctOf(booking['vatRate']),
      suppliesRate: materials['cleany'],
      firstBookingPct: _int(first['pct']),
      morningPct: _int(morning['pct']),
      morningDays: [for (final d in _list(morning['days'])) ?_dowIndex['$d']],
      morningWindow: _str(morning['window']),
      closedDays: closedDaysOf(booking['closedDays']),
    ),
  );
}

/// The booking form's rules from the server's catalogue, over the kit's
/// demo values (`BK.useServerRules`).
void useServerBookingRules(Catalog c) => BK.useServerRules(
  days: c.hours.days,
  leadMinutes: c.hours.leadMinutes,
  daysAhead: c.hours.daysAhead,
  closedDays: c.policy.closedDays,
  windows: [for (final w in c.windows) (k: w.k, from: w.from, to: w.to)],
  maxTypes: c.policy.maxTypes,
  maxTypeHours: c.policy.maxTypeHours,
  maxVisitHours: c.policy.maxVisitHours,
  vatPct: c.policy.vatPct,
);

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
/// `tint`), the app's own [catLook] filling what it leaves out.
CatLook _lookOf(Map<String, dynamic> c) {
  final base = catLook['${c['key']}'];
  final photo = _photoUrl(c['photo']);
  return CatLook(
    img: photo ?? base?.img,
    pos: photo != null ? _str(c['photoPosition']) ?? '50% 50%' : base?.pos,
    icon: _icon(c['icon']) ?? base?.icon ?? 'sparkle',
    tint: _hex(c['tint']) ?? base?.tint ?? 0xFFB38446,
  );
}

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
