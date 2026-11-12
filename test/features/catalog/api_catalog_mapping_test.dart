import 'dart:convert';
import 'dart:io';

import 'package:cleany/features/catalog/data/repositories/api_catalog_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// Real replies from app-api.cleany.qa (11 Nov 2026): `GET /catalog`,
/// every `GET /catalog/{key}` and `GET /companies`.
Map<String, dynamic> _live() => jsonDecode(
  File('test/fixtures/api/catalog_live_2026-11-11.json').readAsStringSync(),
) as Map<String, dynamic>;

void main() {
  test('the live catalogue maps onto the app\'s Catalog', () {
    final live = _live();
    final c = buildCatalog(
      root: live['catalog'] as Map<String, dynamic>,
      details: [
        for (final d in live['categories'] as List) d as Map<String, dynamic>,
      ],
      companies: [
        for (final x in (live['companies'] as Map)['items'] as List)
          x as Map<String, dynamic>,
      ],
      now: DateTime.utc(2026, 11, 11),
    );

    expect(c.kitCategories.map((k) => k.k), contains('residential_cleaning'));
    expect(c.kitCategories.length, 11);
    // Only Cleany: the live server lists no partners yet.
    expect(c.companies.map((p) => p.id), ['cleany']);
    expect(c.shownPartners, isEmpty);
    expect(c.coTypes('cleany'), contains('res_regular'));
    expect(c.typeRate('cleany', 'res_regular'), 40);
    expect(c.typeRate('cleany', 'pl_leak'), isNull);
    expect(c.catFrom('residential_cleaning'), 40);
    expect(c.serviceById('regular')?.rate, 40);
    expect(c.windows.map((w) => w.k), ['morning', 'afternoon', 'evening']);
    expect(c.hours.days['fri'], ['13:00', '20:00']);
    expect(c.policy.firstBookingPct, 15);
    expect(c.policy.morningDays, [0, 1, 2, 3]);
    expect(c.cleany.reviews, 0);
  });
}
