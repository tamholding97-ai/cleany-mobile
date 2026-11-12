import '../../../../core/utils/i18n.dart';
import 'catalog_entities.dart';
import 'kit_entities.dart';

/// The whole catalogue in memory, with the prototype's `kitMap.js` and
/// `catalog.js` lookups. Pure: no Flutter, no network.
class Catalog {
  Catalog({
    required this.services,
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
      out.addAll(_svcTypes[sid] ?? const []);
    }
    if (p.services.containsKey('deep') && p.services.containsKey('office')) {
      out.add('off_deep');
    }
    for (final q in p.quotes) {
      final own = _quoteTypes[q];
      if (own != null) {
        out.addAll(own);
      } else {
        final type = quoteKit[q]?.$2;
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
            kitSvc[k] != null &&
            p.services[kitSvc[k]] != null)
          k: p.services[kitSvc[k]]!,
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
        if (promo.services.contains(kitSvc[k])) k,
    ];
  }

  /// A form type's icon: the API's, else the app's own.
  String typeIcon(String k) {
    final ref = typeOf(k);
    return ref?.type.icon ??
        typeIcons[k] ??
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

  /// A category's photo, icon and tint: the API's, the app's own
  /// [catLook] filling what it has none for.
  CatLook? lookOf(String? k) {
    if (k == null) return null;
    return kitCat(k)?.look ?? catLook[k];
  }

  // ---- ranking ----
  CompanyStats statsOf(String id) {
    final p = companyById(id);
    return CompanyStats(rating: p.rating, reviews: p.reviews, jobs: p.jobs);
  }

  static const _svcTypes = {
    'regular': ['res_regular'],
    'move': ['res_move'],
    'postfinish': ['res_postfinish'],
    'deep': ['deep_home', 'deep_kitchen', 'deep_bath'],
    'office': ['off_regular'],
  };
  static const _quoteTypes = {
    'ac': ['ac_service', 'ac_repair', 'ac_gas', 'ac_install', 'ac_duct'],
    'electrical': ['el_power', 'el_lights', 'el_sockets', 'el_wiring'],
    'plumbing': ['pl_leak', 'pl_block', 'pl_heater', 'pl_fixtures', 'pl_pump'],
    'pest': [
      'pc_general',
      'pc_bedbugs',
      'pc_rodents',
      'pc_termites',
      'pc_flying',
    ],
  };
}

/// The trained service a form type needs (`KIT_SVC`).
const kitSvc = <String, String>{
  'res_regular': 'regular',
  'res_move': 'move',
  'res_postfinish': 'postfinish',
  'com_shop': 'office',
  'com_restaurant': 'office',
  'com_building': 'office',
  'com_facade': 'office',
  'com_hospital': 'office',
  'deep_home': 'deep',
  'deep_kitchen': 'deep',
  'deep_bath': 'deep',
  'deep_upholstery': 'deep',
  'off_regular': 'office',
  'off_deep': 'deep',
  'fm_pools': 'tech',
  'ot_parking': 'tech',
};

/// `SVC_KIT`: hourly service id to the form's category and type.
const svcKit = <String, (String, String)>{
  'regular': ('residential_cleaning', 'res_regular'),
  'move': ('residential_cleaning', 'res_move'),
  'postfinish': ('residential_cleaning', 'res_postfinish'),
  'deep': ('deep_cleaning', 'deep_home'),
  'office': ('office_cleaning', 'off_regular'),
};

/// `QUOTE_KIT`: quoted service id to the form's category and type.
const quoteKit = <String, (String, String?)>{
  'ac': ('ac_maintenance', null),
  'plumbing': ('plumbing', null),
  'electrical': ('electrical_maintenance', null),
  'painting': ('general_repairs', 'gr_painting'),
  'carpentry': ('general_repairs', 'gr_carpentry'),
  'pool': ('facility_management', 'fm_pools'),
  'parquet': ('general_repairs', 'gr_floors'),
  'ceiling': ('general_repairs', 'gr_ceilings'),
  'aluminium': ('general_repairs', 'gr_aluminium'),
  'dishwasher': ('general_repairs', 'gr_appliance'),
  'screed': ('general_repairs', 'gr_civil'),
  'hospitality': ('other_services', 'ot_hospitality'),
  'carwash': ('other_services', 'ot_carwash'),
  'babysitting': ('other_services', 'ot_babysitting'),
  'parking': ('other_services', 'ot_parking'),
  'pest': ('pest_control', null),
  'facade': ('commercial_cleaning', 'com_facade'),
  'upholstery': ('deep_cleaning', 'deep_upholstery'),
  'landscaping': ('other_services', 'ot_landscaping'),
};

const catLook = <String, CatLook>{
  'residential_cleaning': CatLook(
    img: 'svc-regular',
    pos: '42% 40%',
    icon: 'home',
    tint: 0xFFB38446,
  ),
  'commercial_cleaning': CatLook(
    img: 'ob-3',
    pos: '50% 35%',
    icon: 'store',
    tint: 0xFF7A6A8E,
  ),
  'deep_cleaning': CatLook(
    img: 'svc-deep',
    pos: '50% 35%',
    icon: 'sparkle',
    tint: 0xFFA0716E,
  ),
  'office_cleaning': CatLook(
    img: 'svc-office',
    pos: '50% 40%',
    icon: 'briefcase',
    tint: 0xFF5F8E8A,
  ),
  'facility_management': CatLook(
    img: 'co-cleany',
    pos: '55% 35%',
    icon: 'buildings',
    tint: 0xFF4F6475,
  ),
  'ac_maintenance': CatLook(
    img: 'mt-ac',
    pos: '50% 40%',
    icon: 'snowflake',
    tint: 0xFF2F7480,
  ),
  'electrical_maintenance': CatLook(
    img: 'mt-electrical',
    pos: '50% 35%',
    icon: 'lightning',
    tint: 0xFFB38446,
  ),
  'plumbing': CatLook(
    img: 'mt-plumbing',
    pos: '50% 45%',
    icon: 'drop',
    tint: 0xFF34506D,
  ),
  'general_repairs': CatLook(
    img: 'mt-carpentry',
    pos: '50% 35%',
    icon: 'wrench',
    tint: 0xFF8D4F3B,
  ),
  'pest_control': CatLook(icon: 'bug', tint: 0xFF5C4A2C),
  'other_services': CatLook(icon: 'handshake', tint: 0xFF7A3F50),
};

const typeIcons = <String, String>{
  'res_regular': 'broom',
  'res_move': 'package',
  'res_postfinish': 'hardhat',
  'com_shop': 'store',
  'com_restaurant': 'coffee',
  'com_building': 'buildings',
  'com_facade': 'tower',
  'com_hospital': 'shield',
  'deep_home': 'sparkle',
  'deep_kitchen': 'kitchen',
  'deep_bath': 'bath',
  'deep_upholstery': 'couch',
  'off_regular': 'office',
  'off_deep': 'briefcase',
  'fm_integrated': 'buildings',
  'fm_soft': 'spray',
  'fm_hard': 'toolbox',
  'fm_pools': 'pool',
  'ac_service': 'snowflake',
  'ac_repair': 'thermo',
  'ac_gas': 'wind',
  'ac_install': 'toolbox',
  'ac_duct': 'waves',
  'el_power': 'lightning',
  'el_lights': 'bulb',
  'el_sockets': 'lightning',
  'el_wiring': 'toolbox',
  'pl_leak': 'drop',
  'pl_block': 'pipe',
  'pl_heater': 'thermo',
  'pl_fixtures': 'drop',
  'pl_pump': 'pipe',
  'gr_carpentry': 'hammer',
  'gr_painting': 'paint',
  'gr_aluminium': 'window',
  'gr_floors': 'parquet',
  'gr_ceilings': 'ceiling',
  'gr_civil': 'hardhat',
  'gr_appliance': 'wrench',
  'gr_other': 'wrench',
  'pc_general': 'bug',
  'pc_bedbugs': 'bed',
  'pc_rodents': 'bug',
  'pc_termites': 'bug',
  'pc_flying': 'bug',
  'ot_hospitality': 'coffee',
  'ot_carwash': 'car',
  'ot_babysitting': 'baby',
  'ot_parking': 'parking',
  'ot_landscaping': 'plant',
  'ot_other': 'dots',
};
