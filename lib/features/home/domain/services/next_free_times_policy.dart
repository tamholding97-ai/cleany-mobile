import '../../../catalog/domain/entities/catalog_activity.dart';
import '../../../catalog/domain/entities/dashboard_config.dart';

/// Who to show the next free times for.
class FreeTimesTarget {
  const FreeTimesTarget(this.category, this.type);

  final String category;
  final String? type;
}

/// `maybeNextFreeTimes`, without the UI. Null means don't show the pop-up;
/// the rules are the dashboard's: on opening the app or on coming back from
/// a service, for everyone or only customers without an upcoming booking,
/// at most once every N days.
FreeTimesTarget? decideNextFreeTimes({
  required NextAvailableConfig config,
  required CatalogActivity activity,
  required DateTime now,
  required bool hasUpcoming,
  required bool shownThisSession,
  required bool sheetOpen,
  FreeTimesTarget? fallback,
}) {
  if (!config.enabled || sheetOpen) return null;
  final shownAt = activity.shownAt;
  if (config.everyDays > 0 &&
      shownAt != null &&
      now.difference(shownAt) < Duration(days: config.everyDays)) {
    return null;
  }
  if (config.who == 'no_upcoming' && hasUpcoming) return null;
  if (config.when == 'browse') {
    final v = activity.viewed;
    if (v == null) return null;
    final latest = [activity.bookedAt, activity.handledAt]
        .whereType<DateTime>()
        .fold<DateTime?>(null, (a, b) {
          return a == null || b.isAfter(a) ? b : a;
        });
    if (latest != null && !v.at.isAfter(latest)) return null;
    return FreeTimesTarget(v.category, v.type);
  }
  if (shownThisSession) return null;
  final v = activity.viewed;
  if (v != null) return FreeTimesTarget(v.category, v.type);
  if (activity.lastBookedCategory != null) {
    return FreeTimesTarget(
      activity.lastBookedCategory!,
      activity.lastBookedType,
    );
  }
  // A new visitor: the server's `defaults`; none: no pop-up.
  return fallback;
}
