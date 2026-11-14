import 'package:cleany/features/catalog/domain/entities/catalog_activity.dart';
import 'package:cleany/features/catalog/domain/entities/dashboard_config.dart';
import 'package:cleany/features/home/domain/services/next_free_times_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 11, 9, 12);

  FreeTimesTarget? decide(
    NextAvailableConfig config, {
    CatalogActivity activity = const CatalogActivity(),
    bool upcoming = false,
    bool session = false,
    bool sheet = false,
    FreeTimesTarget? fallback = const FreeTimesTarget('cat_a', 'type_a'),
  }) => decideNextFreeTimes(
    fallback: fallback,
    config: config,
    activity: activity,
    now: now,
    hasUpcoming: upcoming,
    shownThisSession: session,
    sheetOpen: sheet,
  );

  const open = NextAvailableConfig();
  const browse = NextAvailableConfig(when: 'browse');

  test('off, or another sheet open: no pop-up', () {
    expect(decide(const NextAvailableConfig(enabled: false)), isNull);
    expect(decide(open, sheet: true), isNull);
  });

  test('on opening: the server\'s default service, once a session', () {
    final t = decide(open);
    expect([t!.category, t.type], ['cat_a', 'type_a']);
    expect(decide(open, session: true), isNull);
  });

  test('no default from the server: no pop-up for a new visitor', () {
    expect(decide(open, fallback: null), isNull);
  });

  test('waits every_days since the last showing', () {
    final a = CatalogActivity(shownAt: now.subtract(const Duration(hours: 23)));
    expect(decide(open, activity: a), isNull);
    final old = CatalogActivity(shownAt: now.subtract(const Duration(days: 2)));
    expect(decide(open, activity: old), isNotNull);
  });

  test('no_upcoming skips customers with a visit; all does not', () {
    expect(decide(open, upcoming: true), isNull);
    expect(
      decide(const NextAvailableConfig(who: 'all'), upcoming: true),
      isNotNull,
    );
  });

  test('on coming back from a service: only if not handled since', () {
    expect(decide(browse), isNull);
    final v = ViewedService(
      category: 'deep_cleaning',
      type: 'deep_home',
      at: now.subtract(const Duration(minutes: 5)),
    );
    expect(
      decide(browse, activity: CatalogActivity(viewed: v))!.type,
      'deep_home',
    );
    expect(
      decide(
        browse,
        activity: CatalogActivity(viewed: v, handledAt: now),
      ),
      isNull,
    );
    expect(
      decide(
        browse,
        activity: CatalogActivity(viewed: v, bookedAt: now),
      ),
      isNull,
    );
  });

  test('on opening prefers the service last looked at', () {
    final v = ViewedService(category: 'plumbing', type: null, at: now);
    expect(
      decide(open, activity: CatalogActivity(viewed: v))!.category,
      'plumbing',
    );
  });
}
