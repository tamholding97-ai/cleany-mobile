import 'package:cleany/features/catalog/data/models/dashboard_config_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const known = ['a', 'b', 'c'];

  test('no config: every category, but no pop-up and no Shop', () {
    final c = normalizeDashboardConfig(null, known);
    expect(c.visibleCategories, known);
    expect(c.nextAvailable.enabled, isFalse);
    expect([c.shop.enabled, c.shop.homeBanner], [false, false]);
    expect(c.defaultCategory, isNull);
  });

  test('the API: options, max and defaults are the server\'s', () {
    final c = normalizeDashboardConfig({
      'nextAvailable': {
        'enabled': true,
        'when': 'open',
        'who': 'all',
        'everyDays': 3,
        'aheadDays': 7,
        'max': 6,
      },
      'options': {
        'everyDays': [1, 3, 7],
        'aheadDays': [3, 7, 14],
        'max': [2, 3, 4, 6],
      },
      'defaults': {'category': 'b', 'type': 'b_1'},
    }, known);
    final n = c.nextAvailable;
    expect([n.enabled, n.everyDays, n.aheadDays, n.max], [true, 3, 7, 6]);
    expect([c.defaultCategory, c.defaultType], ['b', 'b_1']);
  });

  test('a pop-up value left out: no pop-up (nothing guessed)', () {
    final n = normalizeDashboardConfig({
      'nextAvailable': {'enabled': true, 'everyDays': 1},
    }, known).nextAvailable;
    expect(n.enabled, isFalse);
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
    // 5 days ahead isn't one of the choices: no pop-up, not a guess.
    expect(n.enabled, isFalse);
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
