import '../../../../core/utils/i18n.dart';
import 'catalog_entities.dart';
import 'kit_entities.dart';

/// The whole catalogue in memory, with the prototype's `kitMap.js` and
/// `catalog.js` lookups. Pure: no Flutter, no network.
class Catalog {
  Catalog({
    required this.services,
    this.featured = const [],
    required this.maintenance,
    required this.extraServices,
    required this.partnerServices,
    required this.badges,
    required this.companies,
    required this.groups,
    required this.kitCategories,
    required this.families,
    required this.windows,
    required this.hours,
    required this.confirmNote,
    required List<CompanyListing> listing,
    this.policy = const CatalogPolicy(),
    this.maps = const KitMaps(),
  }) : listing = [...listing]
         ..sort(
           (x, y) => y.level != x.level
               ? y.level.compareTo(x.level)
               : y.partnerDays.compareTo(x.partnerDays),
         ) {
    for (var ci = 0; ci < kitCategories.length; ci++) {
      final types = kitCategories[ci].types;
      for (var ti = 0; ti < types.length; ti++) {
        _order[types[ti].k] = ci * 100 + ti;
      }
    }
  }

  final List<CatalogService> services;

  /// Home's featured services (the API's `featured`, type keys); empty:
  /// every service.
  final List<String> featured;

  /// The services Home shows: the featured ones, else all.
  List<CatalogService> get homeServices {
    if (featured.isEmpty) return services;
    final out = [for (final id in featured) ?serviceById(id)];
    return out.isEmpty ? services : out;
  }

  final List<QuoteService> maintenance, extraServices, partnerServices;
  final Map<String, CompanyBadge> badges;
  final List<Company> companies;
  final List<CategoryGroup> groups;
  final List<KitCategory> kitCategories;
  final Map<String, Bilingual> families;
  final List<KitWindow> windows;
  final KitHours hours;
  final Bilingual confirmNote;

  /// Enterprise first, then Premium, then Basic; the longest partners first.
  final List<CompanyListing> listing;
  final CatalogPolicy policy;

  /// The sample's demo ids and their form types; empty against the API,
  /// whose services and quotes use the form's own keys.
  final KitMaps maps;

  final _order = <String, int>{};

  // ---- what's where ----
  static bool isCleany(String? id) => id == null || id == 'cleany';

  Company companyById(String id) =>
      companies.firstWhere((p) => p.id == id, orElse: () => companies.first);

  Company get cleany => companyById('cleany');

  /// `PARTNERS`: everyone except Cleany's own team.
  List<Company> get partners => [
    for (final p in companies)
      if (p.id != 'cleany') p,
  ];

  /// `market.of`.
  CompanyListing? listingOf(String id) {
    for (final l in listing) {
      if (l.id == id) return l;
    }
    return null;
  }

  /// `market.partners()`: the companies the app shows, in its order.
  List<Company> get shownPartners => [
    for (final l in listing) companyById(l.id),
  ];

  CatalogService? serviceById(String id) {
    for (final s in services) {
      if (s.id == id) return s;
    }
    return null;
  }

  QuoteService? quoteById(String id) {
    for (final s in [...maintenance, ...extraServices, ...partnerServices]) {
      if (s.id == id) return s;
    }
    return null;
  }

  CategoryGroup groupById(String id) =>
      groups.firstWhere((c) => c.id == id, orElse: () => groups.first);

  KitCategory? kitCat(String k) {
    for (final c in kitCategories) {
      if (c.k == k) return c;
    }
    return null;
  }

  KitTypeRef? typeOf(String k) {
    for (final c in kitCategories) {
      for (final t in c.types) {
        if (t.k == k) return KitTypeRef(t, c);
      }
    }
    return null;
  }

  List<CatalogService> coServices(Company p) => [
    for (final s in services)
      if (p.services.containsKey(s.id)) s,
  ];

  List<QuoteService> coQuotes(Company p) => [
    for (final q in p.quotes) ?quoteById(q),
  ];

  /// Cleany Services are always booked with Cleany, so their price is Cleany's.
  int fromRate(String serviceId) =>
      cleany.services[serviceId] ?? serviceById(serviceId)?.rate ?? 0;

  // ---- kitMap.js ----
  /// `coTypes`: every form type a company offers, in the form's order.
  List<String> coTypes(String providerId) {
    final p = companyById(providerId);
    final api = p.offeredTypes;
    if (api != null) {
      return [...api]
        ..sort((a, b) => (_order[a] ?? 0).compareTo(_order[b] ?? 0));
    }
    if (isCleany(p.id)) {
      return [
        for (final c in kitCategories)
          for (final t in c.types)
            if (!t.partnerOnly) t.k,
      ];
    }
    final out = <String>{};
    for (final sid in p.services.keys) {
      out.addAll(maps.serviceTypes[sid] ?? const []);
    }
    for (final (a, b, type) in maps.comboTypes) {
      if (p.services.containsKey(a) && p.services.containsKey(b)) out.add(type);
    }
    for (final q in p.quotes) {
      final own = maps.quoteTypes[q];
      if (own != null) {
        out.addAll(own);
      } else {
        final type = quoteKitOf(q)?.$2;
        if (type != null) out.add(type);
      }
    }
    out.addAll(p.kitExtra);
    return out.toList()
      ..sort((a, b) => (_order[a] ?? 0).compareTo(_order[b] ?? 0));
  }

  /// `coCats`: the categories a company can be booked for.
  List<KitCategory> coCats(String providerId) {
    final types = coTypes(providerId).toSet();
    return [
      for (final c in kitCategories)
        if (c.types.any((t) => types.contains(t.k))) c,
    ];
  }

  /// `partnersOf`: the shown partners that offer a booking category.
  List<Company> partnersOf(String catKey) => [
    for (final p in shownPartners)
      if (coCats(p.id).any((c) => c.k == catKey)) p,
  ];

  /// A partner's own rates for the form's cleaning types; null for Cleany.
  Map<String, int>? coRates(String providerId) {
    final p = companyById(providerId);
    if (p.typeRates != null) return p.typeRates;
    if (isCleany(p.id)) return null;
    return {
      for (final k in coTypes(p.id))
        if (typeOf(k)?.type.estRate != null &&
            maps.typeService[k] != null &&
            p.services[maps.typeService[k]] != null)
          k: p.services[maps.typeService[k]]!,
    };
  }

  /// `typeRate`: per worker-hour, or null when quoted.
  int? typeRate(String providerId, String k) {
    final est = typeOf(k)?.type.estRate;
    if (est == null) return null;
    return coRates(providerId)?[k] ?? est;
  }

  /// `catFrom`: the lowest rate in a category for a company.
  int? catFrom(String catKey, [String providerId = 'cleany']) {
    final offered = coTypes(providerId).toSet();
    final rates = [
      for (final t in kitCat(catKey)?.types ?? const <KitType>[])
        if (offered.contains(t.k)) ?typeRate(providerId, t.k),
    ];
    return rates.isEmpty ? null : rates.reduce((a, b) => a < b ? a : b);
  }

  /// The form types a company's own offer applies to.
  List<String> promoTypes(String providerId) {
    final p = companyById(providerId);
    final promo = p.promo;
    if (promo == null) return const [];
    return [
      for (final k in coTypes(p.id))
        if (promo.services.contains(maps.typeService[k] ?? k)) k,
    ];
  }

  /// A form type's icon: the API's, else its category's; a neutral one
  /// when neither has any (styling only).
  String typeIcon(String k) {
    final ref = typeOf(k);
    return ref?.type.icon ??
        maps.typeIcons[k] ??
        lookOf(ref?.cat.k)?.icon ??
        'sparkle';
  }

  /// A form type's name from the catalogue (the API's), or null.
  Bilingual? typeName(String? k) {
    final n = k == null ? null : typeOf(k)?.type.name;
    return n == null || n.en.isEmpty ? null : n;
  }

  /// A category's name from the catalogue (the API's), or null.
  Bilingual? catName(String? k) {
    final n = k == null ? null : kitCat(k)?.name;
    return n == null || n.en.isEmpty ? null : n;
  }

  /// A category's photo, icon and tint (the API's; the sample's own in
  /// sample mode).
  CatLook? lookOf(String? k) {
    if (k == null) return null;
    return kitCat(k)?.look ?? maps.looks[k];
  }

  /// The form's category and type an hourly service books: the sample's
  /// demo id, or (API) the service is the form type itself.
  (String, String)? serviceKit(String id) {
    if (maps.serviceKits[id] case final kit?) return kit;
    final ref = typeOf(id);
    return ref == null ? null : (ref.cat.k, ref.type.k);
  }

  /// The form's category (and type, when it's one) a quoted service opens:
  /// the sample's demo id, or (API) a category key or a type key.
  (String, String?)? quoteKitOf(String id) {
    if (maps.quoteKits[id] case final kit?) return kit;
    if (kitCat(id) != null) return (id, null);
    final ref = typeOf(id);
    return ref == null ? null : (ref.cat.k, ref.type.k);
  }

  // ---- ranking ----
  CompanyStats statsOf(String id) {
    final p = companyById(id);
    return CompanyStats(rating: p.rating, reviews: p.reviews, jobs: p.jobs);
  }
}

/// The sample's demo ids mapped onto the booking form (`kitMap.js`); see
/// `sample_kit_maps.dart`. Empty against the API.
class KitMaps {
  const KitMaps({
    this.serviceKits = const {},
    this.quoteKits = const {},
    this.typeService = const {},
    this.serviceTypes = const {},
    this.quoteTypes = const {},
    this.comboTypes = const [],
    this.looks = const {},
    this.typeIcons = const {},
    this.searchAlso = const {},
  });

  /// Extra search words per category (the sample's `ALSO`).
  final Map<String, String> searchAlso;

  /// Hourly service id → the form's category and type (`SVC_KIT`).
  final Map<String, (String, String)> serviceKits;

  /// Quoted service id → the form's category and type (`QUOTE_KIT`).
  final Map<String, (String, String?)> quoteKits;

  /// Form type → the trained service it needs (`KIT_SVC`).
  final Map<String, String> typeService;

  /// A service's or a quote's form types.
  final Map<String, List<String>> serviceTypes, quoteTypes;

  /// Two services together that add a form type.
  final List<(String, String, String)> comboTypes;

  final Map<String, CatLook> looks;
  final Map<String, String> typeIcons;
}
