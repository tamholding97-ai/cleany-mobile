/// The last service looked at, for the next free times pop-up.
class ViewedService {
  const ViewedService({
    required this.category,
    required this.type,
    required this.at,
  });

  final String category;
  final String? type;
  final DateTime at;
}

/// `activity`: what the pop-up and Search remember, per customer (or per
/// device for a guest).
class CatalogActivity {
  const CatalogActivity({
    this.viewed,
    this.shownAt,
    this.handledAt,
    this.bookedAt,
    this.lastBookedCategory,
    this.lastBookedType,
    this.searches = const [],
  });

  final ViewedService? viewed;
  final DateTime? shownAt, handledAt, bookedAt;
  final String? lastBookedCategory, lastBookedType;
  final List<String> searches;

  CatalogActivity copyWith({
    ViewedService? viewed,
    DateTime? shownAt,
    DateTime? handledAt,
    DateTime? bookedAt,
    String? lastBookedCategory,
    String? lastBookedType,
    List<String>? searches,
  }) => CatalogActivity(
    viewed: viewed ?? this.viewed,
    shownAt: shownAt ?? this.shownAt,
    handledAt: handledAt ?? this.handledAt,
    bookedAt: bookedAt ?? this.bookedAt,
    lastBookedCategory: lastBookedCategory ?? this.lastBookedCategory,
    lastBookedType: lastBookedType ?? this.lastBookedType,
    searches: searches ?? this.searches,
  );
}
