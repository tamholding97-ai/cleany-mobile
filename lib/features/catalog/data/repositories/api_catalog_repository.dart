import '../../../../core/network/api_result.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/utils/i18n.dart';
import '../../domain/entities/catalog.dart';
import '../../domain/entities/catalog_entities.dart';
import '../../domain/entities/dashboard_config.dart';
import '../../domain/entities/kit_entities.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../datasources/catalog_remote_data_source.dart';
import '../models/dashboard_config_model.dart';
import '../sample/sample_catalog_data.dart';

/// The API answers in the request's language only: both sides of a
/// [Bilingual] carry it (a language switch loads the catalogue again).
Bilingual _bi(Object? s) => Bilingual('${s ?? ''}', '${s ?? ''}');

int? _int(Object? v) => v is num ? v.round() : int.tryParse('${v ?? ''}');

Map<String, dynamic> _map(Object? v) =>
    v is Map ? v.cast<String, dynamic>() : const <String, dynamic>{};

List<dynamic> _list(Object? v) => v is List ? v : const [];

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
/// service descriptions, the category groups, the badges); everything that
/// is data — categories, services, prices, companies, hours, discounts,
/// free times — comes from the API. Only Cleany and the API's partners are
/// listed: none of the sample's companies.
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
    _keys = keys;
    _root = root;
    return buildCatalog(
      root: root,
      details: details,
      companies: listed,
      companyPages: pages,
      now: _now(),
    );
  });

  /// No dashboard-config endpoint yet: the defaults, with every category
  /// the API switched on visible.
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
    return ApiResult.success(normalizeDashboardConfig(null, keys));
  }

  /// No reviews in the API yet ("come with Orders and Reviews"): none,
  /// rather than made-up ones.
  @override
  Future<ApiResult<List<CompanyReview>>> getReviews(String companyId) async =>
      const ApiResult.success([]);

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
    final w = '${m['window'] ?? 'morning'}';
    const dows = ['sun', 'mon', 'tue', 'wed', 'thu', 'fri', 'sat'];
    return (day, window) {
      final d = DateTime.tryParse(day);
      return d != null && window == w && days.contains(dows[d.weekday % 7]);
    };
  }
}

/// Builds the [Catalog] from the API's replies. Public for the tests.
Catalog buildCatalog({
  required Map<String, dynamic> root,
  required List<Map<String, dynamic>> details,
  required List<Map<String, dynamic>> companies,
  List<Map<String, dynamic>?> companyPages = const [],
  required DateTime now,
}) {
  final booking = _map(root['booking']);
  final discounts = _map(root['discounts']);
  final cats = [for (final c in _list(root['categories'])) _map(c)];

  // Who offers which form type, at which hourly price.
  final offered = <String, Set<String>>{};
  final rates = <String, Map<String, int>>{};
  final materials = <String, int>{};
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
        types: [
          if (i < details.length)
            for (final t in _list(details[i]['types']))
              () {
                final k = '${_map(t)['key']}';
                return KitType(
                  k: k,
                  name: _bi(_map(t)['name']),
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

  // Cleany's own services: the app's wording, the API's prices; only those
  // Cleany offers now.
  final services = <CatalogService>[
    for (final s in sampleServices)
      if (svcKit[s.id] case final kit?
          when offered['cleany']?.contains(kit.$2) ?? false)
        CatalogService(
          id: s.id,
          icon: s.icon,
          img: s.img,
          pos: s.pos,
          rate: cleanyRates[kit.$2] ?? s.rate,
          minHours: s.minHours,
          defaultHours: s.defaultHours,
          recCleaners: s.recCleaners,
          kind: s.kind,
          name: s.name,
          short: s.short,
          desc: s.desc,
          included: s.included,
          excluded: s.excluded,
        ),
  ];
  bool quoteShown(QuoteService q) {
    final kit = quoteKit[q.id];
    return kit != null && catKeys.contains(kit.$1);
  }

  final base = sampleCompanies.first;
  final cleanyTypes = offered['cleany'] ?? const <String>{};
  final cleany = Company(
    id: 'cleany',
    mark: 'cleany',
    color: cleanyColor ?? base.color,
    color2: base.color2,
    coverImg: base.coverImg,
    coverPos: base.coverPos,
    name: cleanyName != null ? _bi(cleanyName) : base.name,
    tagline: cleanyTagline != null && cleanyTagline.isNotEmpty
        ? _bi(cleanyTagline)
        : base.tagline,
    about: base.about,
    // No ratings, reviews or completed jobs in the API yet.
    rating: 0,
    reviews: 0,
    jobs: 0,
    since: 0,
    response: base.response,
    languages: const Bilingual('', ''),
    badges: base.badges,
    services: {
      for (final e in svcKit.entries)
        e.key: ?cleanyRates[e.value.$2],
    },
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
    final cover = _map(full['cover']);
    final typeRates = rates[id] ?? const <String, int>{};
    partners.add(
      Company(
        id: id,
        mark: 'buildings',
        color: color,
        color2: _darker(color),
        coverImg: cover['large']?.toString() ?? cover['medium']?.toString(),
        coverPos: '50% 50%',
        name: _bi(full['name']),
        tagline: _bi(full['tagline']),
        about: _bi(full['about'] ?? full['tagline']),
        rating: 0,
        reviews: 0,
        jobs: 0,
        since: since?.year ?? 0,
        response: 0,
        languages: const Bilingual('', ''),
        badges: const [],
        services: {
          for (final e in svcKit.entries)
            e.key: ?typeRates[e.value.$2],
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
    maintenance: [
      for (final q in sampleMaintenance)
        if (quoteShown(q)) q,
    ],
    extraServices: [
      for (final q in sampleExtraServices)
        if (quoteShown(q)) q,
    ],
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
    windows: windows.isEmpty ? sampleWindows : windows,
    hours: KitHours(
      days: {
        for (final e in _map(booking['hours']).entries)
          e.key: [for (final x in _list(e.value)) '$x'],
      },
      leadMinutes: _int(booking['leadMinutes']) ?? sampleHours.leadMinutes,
      daysAhead: _int(booking['daysAhead']) ?? sampleHours.daysAhead,
    ),
    confirmNote: sampleConfirmNote,
    listing: listing,
    policy: CatalogPolicy(
      maxVisitHours: _int(booking['maxVisitHours']) ?? 10,
      suppliesRate: materials['cleany'] ?? 10,
      firstBookingPct: _int(first['pct']) ?? 0,
      morningPct: _int(morning['pct']) ?? 0,
      morningDays: [
        for (final d in _list(morning['days'])) ?_dowIndex['$d'],
      ],
    ),
  );
}
