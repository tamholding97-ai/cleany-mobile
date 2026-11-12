import 'package:cleany/features/catalog/data/models/dashboard_config_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const known = ['a', 'b', 'c'];

  test('null config gives the defaults', () {
    final c = normalizeDashboardConfig(null, known);
    expect(c.visibleCategories, known);
    final n = c.nextAvailable;
    expect(
      [n.enabled, n.when, n.who, n.everyDays, n.aheadDays],
      [true, 'open', 'no_upcoming', 1, 3],
    );
    expect([c.shop.enabled, c.shop.homeBanner], [true, true]);
  });

  test(
    'keeps the dashboard order, drops unknown and repeated, adds missing',
    () {
      final c = normalizeDashboardConfig({
        'categories': [
          {'k': 'c', 'visible': false},
          {'k': 'zzz'},
          {'k': 'a'},
          {'k': 'a', 'visible': false},
          'nonsense',
        ],
      }, known);
      expect(c.categories.map((x) => x.k), ['c', 'a', 'b']);
      expect(c.visibleCategories, ['a', 'b']);
    },
  );

  test('only the allowed choices are kept', () {
    final n = normalizeDashboardConfig({
      'next_available': {
        'enabled': 0,
        'when': 'browse',
        'who': 'all',
        'every_days': '7',
        'ahead_days': 5,
      },
    }, known).nextAvailable;
    expect(n.enabled, isTrue); // only false turns it off
    expect(n.when, 'browse');
    expect(n.who, 'all');
    expect(n.everyDays, 7);
    expect(n.aheadDays, 3);
  });

  test('unknown values fall back', () {
    final n = normalizeDashboardConfig({
      'next_available': {
        'enabled': false,
        'when': 'sometimes',
        'who': 'nobody',
        'every_days': 'x',
      },
    }, known).nextAvailable;
    expect(
      [n.enabled, n.when, n.who, n.everyDays],
      [false, 'open', 'no_upcoming', 1],
    );
  });

  test('shop flags', () {
    final s = normalizeDashboardConfig({
      'shop': {'enabled': false, 'home_banner': false},
    }, known).shop;
    expect([s.enabled, s.homeBanner], [false, false]);
  });
}
