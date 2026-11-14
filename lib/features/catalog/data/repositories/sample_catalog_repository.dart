import '../../../../core/network/api_result.dart';
import '../../../../core/network/paged.dart';
import '../../../../core/sample/sample_support.dart';
import '../../../../core/utils/i18n.dart';
import '../../domain/entities/catalog.dart';
import '../../domain/entities/catalog_activity.dart';
import '../../domain/entities/catalog_entities.dart';
import '../../domain/entities/dashboard_config.dart';
import '../../domain/entities/kit_entities.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../../domain/services/kit_windows.dart';
import '../models/dashboard_config_model.dart';
import '../sample/sample_catalog_data.dart';
import '../sample/sample_kit_maps.dart';

/// The prototype's dashboard config (`appConfig.js` defaults): what the
/// sample shows when a test gives none.
const sampleDashboardConfig = <String, dynamic>{
  'next_available': {
    'enabled': true,
    'when': 'open',
    'who': 'no_upcoming',
    'every_days': 1,
    'ahead_days': 3,
  },
  'shop': {'enabled': true, 'home_banner': true},
};

/// Packages from `server/company.js`'s `SAMPLE`: every sample partner has
/// an active account and one running (Enterprise ones are featured).
CompanyListing _enterprise(String id, int days) => CompanyListing(
  id: id,
  level: 3,
  featured: true,
  maxServices: 0,
  partnerDays: days,
);
CompanyListing _premium(String id, int days) => CompanyListing(
  id: id,
  level: 2,
  featured: false,
  maxServices: 15,
  partnerDays: days,
);
CompanyListing _basic(String id, int days) => CompanyListing(
  id: id,
  level: 1,
  featured: false,
  maxServices: 5,
  partnerDays: days,
);

Catalog buildSampleCatalog() => Catalog(
  services: sampleServices,
  maintenance: sampleMaintenance,
  extraServices: sampleExtraServices,
  partnerServices: samplePartnerServices,
  badges: sampleBadges,
  companies: sampleCompanies,
  groups: sampleCategoryGroups,
  kitCategories: sampleKitCategories,
  families: sampleFamilies,
  windows: sampleWindows,
  hours: sampleHours,
  confirmNote: sampleConfirmNote,
  policy: CatalogPolicy.sample,
  maps: sampleKitMaps,
  listing: [
    _enterprise('lumen', 140),
    _enterprise('saqr', 128),
    _premium('sahab', 120),
    _premium('breeze', 96),
    _premium('haris', 88),
    _premium('sidra', 60),
    _basic('najma', 80),
    _basic('bareeq', 70),
    _basic('majlis', 44),
    _basic('rawdah', 38),
    _basic('wadi', 30),
  ],
);

CompanyReview _noorReview(
  String id,
  int rating,
  int days,
  String text,
  DateTime seededAt,
) => CompanyReview(
  id: id,
  name: const Bilingual('Noor A.', 'Noor A.'),
  rating: rating,
  at: seededAt.subtract(Duration(days: days)),
  text: Bilingual(text, text),
);

/// `server/seed.js`: the sample customer's published reviews.
final _seededReviews = <(String, CompanyReview Function(DateTime))>[
  (
    'cleany',
    (at) => _noorReview(
      'r_seed0',
      4,
      41,
      'Lovely work in the living room. The balcony glass was missed, but support sorted it quickly.',
      at,
    ),
  ),
  (
    'cleany',
    (at) => _noorReview(
      'r_seed1',
      5,
      23,
      'On time and very thorough. The kitchen has never looked better.',
      at,
    ),
  ),
  (
    'lumen',
    (at) => _noorReview(
      'r_seed5',
      5,
      33,
      'Rosa was careful with everything and the flat smelled lovely.',
      at,
    ),
  ),
];

/// Mirrors `server/api.js`: `catalog`, `companies`, `appConfig` and
/// `form.nextWindows`, with the prototype's sample data. Free times follow
/// the form's opening rules; there is no staff schedule to check here until
/// bookings exist, so every open time of day counts as free.
class SampleCatalogRepository implements CatalogRepository {
  SampleCatalogRepository({
    DateTime Function()? clock,
    this.rawConfig,
    Future<bool> Function()? isSampleCustomer,
  }) : _isSampleCustomer = isSampleCustomer ?? (() async => false),
       _now = clock ?? DateTime.now,
       _seededAt = (clock ?? DateTime.now)();

  final DateTime Function() _now;

  /// Is the signed-in member Noor, who wrote the seeded reviews?
  final Future<bool> Function() _isSampleCustomer;

  /// The dashboard's config as served; null is the defaults.
  final Map<String, dynamic>? rawConfig;
  final DateTime _seededAt;

  final Catalog _catalog = buildSampleCatalog();

  @override
  Future<ApiResult<Catalog>> getCatalog() async {
    await sampleDelay();
    return ApiResult.success(_catalog);
  }

  @override
  Future<ApiResult<DashboardConfig>> getDashboardConfig() async {
    await sampleDelay();
    return ApiResult.success(
      normalizeDashboardConfig(rawConfig ?? sampleDashboardConfig, [
        for (final c in _catalog.kitCategories) c.k,
      ]),
    );
  }

  @override
  Future<ApiResult<Paged<CompanyReview>>> getReviews(
    String companyId, {
    int page = 1,
    int pageSize = 20,
  }) async {
    await sampleDelay();
    final p = _catalog.companyById(companyId);
    final own = await _isSampleCustomer();
    final reviews = [
      for (final seeded in _seededReviews)
        if (seeded.$1 == p.id) _owned(seeded.$2(_seededAt), own),
      for (final (i, r) in p.reviewsList.indexed)
        CompanyReview(
          id: '${p.id}$i',
          name: r.name,
          rating: r.rating,
          at: _seededAt.subtract(Duration(days: r.days)),
          text: r.text,
        ),
    ]..sort((a, b) => b.at.compareTo(a.at));
    // Everything as one page.
    final items = page == 1 ? reviews : const <CompanyReview>[];
    return ApiResult.success(
      Paged(items: items, total: reviews.length, page: page, hasMore: false),
    );
  }

  CompanyReview _owned(CompanyReview r, bool own) => CompanyReview(
    id: r.id,
    name: r.name,
    rating: r.rating,
    at: r.at,
    text: r.text,
    own: own,
  );

  KitWindows get _windows => KitWindows(_catalog.windows, _catalog.hours);

  bool _promo(String day, String w) =>
      _catalog.policy.morningOn(KitWindows.dowIndex(day), w);

  @override
  Future<ApiResult<List<FreeWindow>>> getNextWindows({
    required String category,
    String? type,
    String providerId = 'cleany',
    required int aheadDays,
    required int max,
  }) async {
    await sampleDelay();
    final c = _catalog.kitCat(category);
    if (c == null) return const ApiResult.success([]);
    final offered = _catalog.coTypes(providerId).toSet();
    String? k;
    if (type != null && offered.contains(type)) {
      k = type;
    } else {
      for (final x in c.types) {
        if (offered.contains(x.k)) {
          k = x.k;
          break;
        }
      }
    }
    if (k == null) return const ApiResult.success([]);
    final now = _now();
    final out = <FreeWindow>[];
    final t0 = KitWindows.today(now);
    for (var i = 0; i <= aheadDays && out.length < max; i++) {
      final day = KitWindows.addDays(t0, i);
      for (final w in _catalog.windows) {
        if (out.length >= max) break;
        if (_windows.open(day, w.k, now)) {
          out.add(
            FreeWindow(
              day: day,
              window: w.k,
              promo: _promo(day, w.k) && c.family == 'cleaning',
              category: category,
              type: k,
            ),
          );
        }
      }
    }
    return ApiResult.success(out);
  }

  @override
  Future<ApiResult<EarliestWindow?>> getEarliestWindow(String serviceId) async {
    await sampleDelay();
    final now = _now();
    var day = KitWindows.today(now);
    for (var i = 0; i < 14; i++) {
      for (final w in _catalog.windows) {
        if (_windows.open(day, w.k, now)) {
          return ApiResult.success(EarliestWindow(day: day, window: w.k));
        }
      }
      day = KitWindows.addDays(day, 1);
    }
    return const ApiResult.success(null);
  }
}

/// In memory, one record per customer (or `guest`).
class SampleActivityStore implements ActivityStore {
  final _byOwner = <String, CatalogActivity>{};

  @override
  CatalogActivity read(String owner) =>
      _byOwner[owner] ?? const CatalogActivity();

  @override
  void write(String owner, CatalogActivity activity) =>
      _byOwner[owner] = activity;
}
