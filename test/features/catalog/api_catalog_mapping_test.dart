import 'dart:convert';
import 'dart:io';

import 'package:cleany/features/catalog/data/repositories/api_catalog_repository.dart';
import 'package:cleany/core/utils/i18n.dart';
import 'package:cleany/features/catalog/domain/entities/kit_entities.dart';
import 'package:cleany/features/catalog/presentation/pages/company_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

/// Real replies from app-api.cleany.qa (11 Nov 2026): `GET /catalog`,
/// every `GET /catalog/{key}` and `GET /companies`.
Map<String, dynamic> _live() => jsonDecode(
  File('test/fixtures/api/catalog_live_2026-11-11.json').readAsStringSync(),
) as Map<String, dynamic>;

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('ar');
  });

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

  test('photos, icons, names and company details come from the API', () {
    final live = jsonDecode(
      File('test/fixtures/api/catalog_live_2026-11-12.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final pages = [
      for (final p in live['companyPages'] as List) p as Map<String, dynamic>,
    ];
    final companies = [
      for (final x in (live['companies'] as Map)['items'] as List)
        x as Map<String, dynamic>,
    ];
    final c = buildCatalog(
      root: live['catalog'] as Map<String, dynamic>,
      details: [
        for (final d in live['categories'] as List) d as Map<String, dynamic>,
      ],
      companies: companies,
      companyPages: [
        for (final x in companies)
          pages.firstWhere((p) => (p['company'] as Map)['id'] == x['id']),
      ],
      now: DateTime.utc(2026, 11, 12),
    );

    // The category's photo, its focus, icon and tint: the API's.
    final res = c.lookOf('residential_cleaning')!;
    expect(
      res.img,
      'https://api.cleany.qa/media/catalogue/seed/residential_cleaning-large.webp',
    );
    expect(res.pos, '42% 40%');
    expect(res.icon, 'home');
    expect(res.tint, 0xFFB38446);
    // Pest control has no picture of its own in the app: the API's now.
    expect(c.lookOf('pest_control')!.img, startsWith('https://'));
    expect(c.lookOf('pest_control')!.pos, '12% 55%');

    // A form type's icon and name.
    expect(c.typeIcon('res_move'), 'package');
    expect(c.typeName('deep_kitchen')?.en, isNotEmpty);

    // Cleany's services: the API's names and minimum hours; the app's
    // photo while the API has none.
    final regular = c.serviceById('regular')!;
    expect(regular.name.en, 'Regular home cleaning');
    expect(regular.img, 'svc-regular');
    expect(c.serviceById('move')!.minHours, 4);

    // A quoted service standing for a whole category: its name and photo.
    final ac = c.quoteById('ac')!;
    expect(ac.name.en, 'AC Maintenance');
    expect(ac.img, startsWith('https://'));
    // One form type of a category: the type's name, the app's picture.
    final painting = c.quoteById('painting')!;
    expect(painting.img, 'mt-painting');
    expect(painting.icon, 'paint');

    // Partners: hours, areas, materials price and about from the API.
    final sidra = c.companyById('5a1d0000-0000-4000-8000-000000000001');
    expect(sidra.name.en, 'Sidra Cleaning Services');
    expect(sidra.hoursLabel, 'Saturday to Thursday · 08:00–20:00');
    expect(sidra.areas, contains('Lusail'));
    expect(sidra.materialsRate, 12);
    expect(sidra.about.en, startsWith('Sidra cleans homes'));
    expect(sidra.logo, isNull);
    expect(sidra.coverImg, isNull);
    expect(c.cleany.materialsRate, 10);
    expect(c.cleany.response, 0);
  });

  test('a company logo and cover from the API are kept', () {
    final c = buildCatalog(
      root: const {'categories': []},
      details: const [],
      companies: const [
        {
          'id': 'x1',
          'name': 'Acme',
          'color': '#112233',
          'logo': {
            'small': 'https://cdn/x-s.webp',
            'large': 'https://cdn/x.webp',
          },
          'cover': {'medium': 'https://cdn/c.webp'},
        },
      ],
      now: DateTime.utc(2026, 11, 12),
    );
    final p = c.companyById('x1');
    expect(p.logo, 'https://cdn/x.webp');
    expect(p.coverImg, 'https://cdn/c.webp');
    expect(p.hasCover, isTrue);
  });

  test('Cleany\'s service hours read as one line', () {
    const hours = KitHours(
      days: {
        'sat': ['08:00', '20:00'],
        'sun': ['08:00', '20:00'],
        'mon': ['08:00', '20:00'],
        'tue': ['08:00', '20:00'],
        'wed': ['08:00', '20:00'],
        'thu': ['08:00', '20:00'],
        'fri': ['13:00', '20:00'],
      },
      leadMinutes: 120,
      daysAhead: 30,
    );
    expect(
      serviceHoursText(Fmt('en'), hours),
      'Sat – Thu 8:00 AM – 8:00 PM · Fri 1:00 PM – 8:00 PM',
    );
    expect(
      serviceHoursText(
        Fmt('en'),
        const KitHours(days: {}, leadMinutes: 0, daysAhead: 0),
      ),
      isNull,
    );
  });
}
