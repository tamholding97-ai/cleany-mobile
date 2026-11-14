import 'dart:convert';
import 'dart:io';

import 'package:cleany/features/catalog/data/datasources/search_remote_data_source.dart';
import 'package:cleany/features/catalog/data/models/dashboard_config_model.dart';
import 'package:cleany/features/catalog/data/repositories/api_catalog_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/live_api.dart';

/// Real replies from app-api.cleany.qa (12 Nov 2026).
final Map<String, dynamic> _live = jsonDecode(
  File('test/fixtures/api/app_live_2026-11-12.json').readAsStringSync(),
) as Map<String, dynamic>;

Map<String, dynamic> _data(String k) =>
    (_live[k] as Map<String, dynamic>)['data'] as Map<String, dynamic>;

void main() {
  test('GET /app/config drives Home: order, pop-up, Shop, defaults', () {
    final config = liveOf('config');
    final keys = [
      for (final c in config['categories'] as List) '${(c as Map)['key']}',
    ];
    final c = normalizeDashboardConfig(config, keys);
    expect(c.visibleCategories.first, 'residential_cleaning');
    expect(c.visibleCategories, hasLength(11));
    expect(c.nextAvailable.enabled, isTrue);
    expect(c.nextAvailable.who, 'no_upcoming');
    expect(c.nextAvailable.aheadDays, 3);
    expect(c.nextAvailable.max, 4);
    expect([c.shop.enabled, c.shop.homeBanner], [true, true]);
    expect(
      [c.defaultCategory, c.defaultType],
      ['residential_cleaning', 'res_regular'],
    );
  });

  test('the API\'s camelCase switches and hidden categories', () {
    final c = normalizeDashboardConfig(
      {
        'categories': [
          {'key': 'b', 'visible': false},
          {'key': 'a', 'visible': true},
        ],
        'nextAvailable': {
          'enabled': false,
          'when': 'browse',
          'who': 'all',
          'everyDays': 7,
          'aheadDays': 14,
          'max': 4,
        },
        'shop': {'enabled': false, 'homeBanner': false},
      },
      const ['a', 'b'],
    );
    expect(c.categories.map((x) => x.k), ['b', 'a']);
    expect(c.visibleCategories, ['a']);
    final n = c.nextAvailable;
    expect(
      [n.enabled, n.when, n.who, n.everyDays, n.aheadDays],
      [false, 'browse', 'all', 7, 14],
    );
    expect([c.shop.enabled, c.shop.homeBanner], [false, false]);
  });

  test('a company\'s reviews: live (none yet) and the spec\'s example', () {
    expect(companyReviewsFromJson(_data('companyReviews')), isEmpty);
    final r = companyReviewsFromJson({
      'average': 4.8,
      'count': 37,
      'items': [
        {
          'rating': 5,
          'tags': ['On time'],
          'comment': 'Great team',
          'reply': null,
          'name': 'Aisha',
          'createdAt': '2026-11-10T09:00:00.000Z',
        },
      ],
    });
    expect(r.single.rating, 5);
    expect(r.single.name.en, 'Aisha');
    expect(r.single.text.en, 'Great team');
    expect(r.single.at, DateTime.utc(2026, 11, 10, 9));
  });

  test('a partner\'s rating comes from its reviews\' summary', () {
    final live = jsonDecode(
      File('test/fixtures/api/catalog_live_2026-11-11.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final c = buildCatalog(
      root: live['catalog'] as Map<String, dynamic>,
      details: [
        for (final d in live['categories'] as List) d as Map<String, dynamic>,
      ],
      companies: const [
        {'id': 'p1', 'name': 'Sidra Cleaning Services', 'color': '#3E7C6B'},
      ],
      companyRatings: const [
        {'average': 4.8, 'count': 37},
      ],
      now: DateTime.utc(2026, 11, 12),
    );
    expect(c.statsOf('p1').rating, 4.8);
    expect(c.statsOf('p1').reviews, 37);
  });

  test('GET /search/home: recent, popular and trending', () {
    final live = searchHomeFromJson(_data('searchHome'));
    expect(live.popular, contains('Deep cleaning'));
    expect(live.recent, isEmpty);
    final h = searchHomeFromJson({
      'recent': [
        {'id': '12', 'query': 'sofa', 'at': '2026-11-12T08:00:00Z'},
      ],
      'popular': ['Deep cleaning'],
      'trending': [
        {'query': 'pest control', 'searches': 18},
      ],
    });
    expect(h.recent.single.id, '12');
    expect(h.recent.single.query, 'sofa');
    expect(h.trending, ['pest control']);
  });
}
