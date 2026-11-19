import '../../../../core/utils/i18n.dart';

/// One of the booking form's service types (`bookingKit.js`).
class KitType {
  const KitType({
    required this.k,
    required this.name,
    this.partnerOnly = false,
    this.estRate,
    this.icon,
  });

  final String k;
  final Bilingual name;
  final bool partnerOnly;

  /// The API's icon name for the type (`broom`); null in the sample.
  final String? icon;

  /// Per worker-hour, when the type has a price estimate; otherwise quoted.
  final int? estRate;
}

/// One of the booking form's categories.
class KitCategory {
  const KitCategory({
    required this.k,
    required this.family,
    required this.name,
    required this.desc,
    required this.types,
    this.look,
    this.tips,
    this.keywords = const [],
    this.partnerCount,
  });

  /// How many companies besides Cleany offer it (`categories[].providers`,
  /// Cleany left out); null when the catalogue didn't list them.
  final int? partnerCount;

  /// Search words (the API's `keywords`, both languages).
  final List<String> keywords;

  /// "Good to know" (the API's `tips`); null: the sample's own wording.
  final List<String>? tips;

  final String k, family;
  final Bilingual name, desc;
  final List<KitType> types;

  /// The API's photo, icon and tint for the category (the app's own
  /// [catLook] filling what it leaves out); null in the sample.
  final CatLook? look;
}

/// `BK.typeOf`: a type and the category it sits in.
class KitTypeRef {
  const KitTypeRef(this.type, this.cat);

  final KitType type;
  final KitCategory cat;
}

/// A time of day (`options.window`).
class KitWindow {
  const KitWindow({
    required this.k,
    required this.name,
    required this.from,
    required this.to,
  });

  final String k;
  final Bilingual name;
  final String from, to;
}

/// `hours`: service hours by weekday (`sun`...), lead time, how far ahead.
class KitHours {
  const KitHours({
    required this.days,
    required this.leadMinutes,
    required this.daysAhead,
  });

  final Map<String, List<String>> days;
  final int leadMinutes, daysAhead;
}

/// `CAT_LOOK`: a category's picture, icon and tint.
class CatLook {
  const CatLook({
    this.img,
    this.pos,
    this.tile,
    required this.icon,
    required this.tint,
  });

  final String? img, pos;

  /// The photo's `medium` size, for the category tiles (`img` is the
  /// largest one sent, for the category's page).
  final String? tile;
  final String icon;
  final int tint;
}

/// `next_available`: one open time of day.
class FreeWindow {
  const FreeWindow({
    required this.day,
    required this.window,
    required this.promo,
    required this.category,
    required this.type,
  });

  /// `YYYY-MM-DD`, Qatar.
  final String day;
  final String window;
  final bool promo;
  final String category, type;
}

/// `catalog.nextWindowAll()` entry: the earliest time of day for a service.
class EarliestWindow {
  const EarliestWindow({required this.day, required this.window});

  final String day, window;
}
