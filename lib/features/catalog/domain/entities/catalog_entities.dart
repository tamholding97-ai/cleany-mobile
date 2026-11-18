import '../../../../core/utils/i18n.dart';

/// `SERVICES`: Cleany's own cleaning services, booked by the hour.
class CatalogService {
  const CatalogService({
    required this.id,
    required this.icon,
    required this.img,
    required this.pos,
    required this.rate,
    required this.minHours,
    required this.defaultHours,
    required this.recCleaners,
    required this.kind,
    required this.name,
    required this.short,
    required this.desc,
    required this.included,
    required this.excluded,
  });

  final String id, icon, img, pos, kind;
  final int rate, minHours, defaultHours, recCleaners;
  final Bilingual name, short, desc;
  final List<Bilingual> included, excluded;
}

/// A service done after a free inspection (`MAINTENANCE`, `EXTRA_SERVICES`,
/// `PARTNER_SERVICES`).
class QuoteService {
  const QuoteService({
    required this.id,
    this.img,
    this.pos,
    required this.icon,
    required this.name,
  });

  final String id, icon;

  /// A prototype image name or the API's photo URL, and its focus.
  final String? img, pos;
  final Bilingual name;
}

class CompanyBadge {
  const CompanyBadge({required this.icon, required this.label});

  final String icon;
  final Bilingual label;
}

class CompanyPromo {
  const CompanyPromo({required this.pct, required this.services});

  final int pct;

  /// Hourly service ids (`deep`, `regular`).
  final List<String> services;
}

/// A published review as it sits in the sample catalogue.
class SampleReview {
  const SampleReview({
    required this.name,
    required this.rating,
    required this.days,
    required this.text,
  });

  final Bilingual name;
  final int rating, days;
  final Bilingual text;
}

/// `PROVIDERS`: Cleany's own team or a partner company.
class Company {
  const Company({
    required this.id,
    required this.mark,
    required this.color,
    required this.color2,
    this.coverImg,
    this.coverPos,
    required this.name,
    required this.tagline,
    required this.about,
    required this.rating,
    required this.reviews,
    required this.jobs,
    required this.since,
    required this.response,
    required this.languages,
    required this.badges,
    required this.services,
    required this.quotes,
    this.kitExtra = const [],
    this.promo,
    this.reviewsList = const [],
    this.offeredTypes,
    this.typeRates,
    this.website = '',
    this.logo,
    this.materialsRate,
    this.hoursLabel = '',
    this.areas = const [],
    this.promoText,
  });

  final String id, mark;

  /// ARGB, so the domain stays free of Flutter's `Color`.
  final int color, color2;
  final String? coverImg, coverPos;
  final Bilingual name, tagline, about, languages;
  final double rating;
  final int reviews, jobs, since, response;
  final List<String> badges;

  /// Hourly rate by service id.
  final Map<String, int> services;
  final List<String> quotes, kitExtra;
  final CompanyPromo? promo;
  final List<SampleReview> reviewsList;

  /// From the API: the booking form's types this company offers now, in
  /// place of the sample's service ids ([services], [quotes]). Null in the
  /// sample.
  final List<String>? offeredTypes;

  /// From the API: the hourly price per worker-hour by form type (only the
  /// types priced by the hour). Null in the sample.
  final Map<String, int>? typeRates;
  final String website;

  /// From the API: the company's logo URL, shown in place of its mark.
  final String? logo;

  /// From the API: the company's price for cleaning materials per
  /// worker-hour; null for the catalogue's own rate.
  final int? materialsRate;

  /// From the API: its working days and hours (`Saturday to Thursday ·
  /// 08:00–20:00`) and the areas it serves; empty when it has none.
  final String hoursLabel;
  final List<String> areas;

  /// The company's own offer line (`promo`), as written in the dashboard.
  final String? promoText;

  bool get hasCover => coverImg != null;

  /// `coFrom`: the lowest hourly rate, or null for quote-only companies.
  int? get fromRate =>
      services.isEmpty ? null : services.values.reduce((a, b) => a < b ? a : b);
}

/// The catalogue rating blended with this session's reviews (`companies.stats`).
class CompanyStats {
  const CompanyStats({
    required this.rating,
    required this.reviews,
    required this.jobs,
  });

  final double rating;
  final int reviews, jobs;
}

/// One review on a company's page.
class CompanyReview {
  const CompanyReview({
    required this.id,
    required this.name,
    required this.rating,
    required this.at,
    required this.text,
    this.own = false,
  });

  final String id;
  final Bilingual name;
  final int rating;
  final DateTime at;
  final Bilingual text;
  final bool own;
}

/// `market.list()`'s row: a company the app shows and its package.
class CompanyListing {
  const CompanyListing({
    required this.id,
    required this.level,
    required this.featured,
    required this.maxServices,
    required this.partnerDays,
  });

  final String id;

  /// Enterprise 3, Premium 2, Basic 1.
  final int level;
  final bool featured;

  /// 0 means every service.
  final int maxServices;

  /// How long ago it became a partner.
  final int partnerDays;
}

/// `CATEGORIES`: the two groups of Cleany Services.
class CategoryGroup {
  const CategoryGroup({
    required this.id,
    required this.icon,
    required this.tint,
    required this.img,
    required this.name,
    required this.sub,
    required this.kit,
  });

  final String id, icon, img;
  final int tint;
  final Bilingual name, sub;

  /// The booking form's category keys.
  final List<String> kit;
}

/// `CONFIG`'s values the catalogue pages show. Against the API each one
/// is the server's (`GET /catalog` `booking` and `discounts`, the
/// companies' `materialsPerHour`); null when it has none, and whatever
/// would show it is left out or worded without it. [sample] is the
/// prototype's demo backend.
class CatalogPolicy {
  const CatalogPolicy({
    this.maxCleaners,
    this.maxVisitHours,
    this.maxTypes,
    this.maxTypeHours,
    this.vatPct,
    this.suppliesRate,
    this.rescheduleMinHours,
    this.freeCancelHours,
    this.lateCancelFeePct,
    this.firstBookingPct,
    this.morningPct,
    this.morningDays = const [],
    this.morningWindow,
    this.closedDays = const [],
    this.siteVisitMinutes,
    this.siteVisitFee,
    this.quoteValidDays,
    this.firstBookingCategories = const [],
  });

  /// `CONFIG` in `server/engine.js`.
  static const sample = CatalogPolicy(
    maxCleaners: 3,
    maxVisitHours: 10,
    maxTypes: 4,
    maxTypeHours: 8,
    vatPct: 0,
    suppliesRate: 10,
    rescheduleMinHours: 24,
    freeCancelHours: 24,
    lateCancelFeePct: 50,
    firstBookingPct: 15,
    morningPct: 10,
    morningDays: [0, 1, 2, 3],
    morningWindow: 'morning',
  );

  final int? maxCleaners, maxVisitHours, maxTypes, maxTypeHours;

  /// VAT in percent (5 for 5 %).
  final num? vatPct;
  final num? suppliesRate;
  final int? rescheduleMinHours, freeCancelHours, lateCancelFeePct;
  final int? firstBookingPct, morningPct;

  /// 0 = Sunday.
  final List<int> morningDays;

  /// The time of day the morning offer is for (`morning`).
  final String? morningWindow;

  /// Days with no visits (`2026-12-18`).
  final List<String> closedDays;

  /// `booking.policy.siteVisitMinutes`, `quoteValidDays`.
  final int? siteVisitMinutes, quoteValidDays;

  /// `booking.policy.siteVisitFee` (C160): 0 the inspection is free, a
  /// number its fee in QAR; null the server didn't say (neutral wording).
  final num? siteVisitFee;

  /// The categories the first booking's discount is for.
  final List<String> firstBookingCategories;

  bool get hasMorningOffer =>
      (morningPct ?? 0) > 0 && morningDays.isNotEmpty && morningWindow != null;

  /// The morning offer on [window] of a day that is [dow] (0 = Sunday).
  bool morningOn(int dow, String window) =>
      hasMorningOffer && window == morningWindow && morningDays.contains(dow);
}
