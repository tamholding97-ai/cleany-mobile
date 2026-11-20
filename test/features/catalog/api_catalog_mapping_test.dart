import 'package:cleany/features/catalog/data/repositories/api_catalog_repository.dart';
import 'package:cleany/core/utils/i18n.dart';
import 'package:cleany/features/catalog/domain/entities/kit_entities.dart';
import 'package:cleany/features/catalog/presentation/pages/company_page.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/live_api.dart';

import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('ar');
  });

  test('the live catalogue maps onto the app\'s Catalog', () {
    final c = liveCatalog();
    expect(c.kitCategories.map((k) => k.k), contains('residential_cleaning'));
    expect(c.kitCategories.length, 11);
    expect(c.companies.first.id, 'cleany');
    expect(c.coTypes('cleany'), contains('res_regular'));
    expect(c.typeRate('cleany', 'res_regular'), 40);
    expect(c.typeRate('cleany', 'pl_leak'), isNull);
    expect(c.catFrom('residential_cleaning'), 40);
    // Cleany's services are its hourly form types, the API's keys.
    expect(c.serviceById('res_regular')?.rate, 40);
    expect(c.serviceById('regular'), isNull);
    expect(c.serviceKit('res_regular'), (
      'residential_cleaning',
      'res_regular',
    ));
    // The featured ones first, as the API lists them.
    expect(c.homeServices.first.id, 'res_regular');
    // The quoted services are the API's quoted categories.
    expect(c.maintenance.map((q) => q.id), contains('ac_maintenance'));
    expect(c.quoteKitOf('ac_maintenance'), ('ac_maintenance', null));
    // Groups are the API's families, each with its categories.
    expect(c.groups.map((g) => g.id), [
      'cleaning',
      'maintenance',
      'repair',
      'facility',
      'other',
    ]);
    expect(c.families['repair']?.en, 'Repairs');
    // Nothing of the sample's presented as the API's.
    expect(c.serviceById('res_regular')?.included, isEmpty);
    expect(c.cleany.about.en, isEmpty);
    expect(c.windows.map((w) => w.k), ['morning', 'afternoon', 'evening']);
    expect(c.windows.first.name.en, 'Morning');
    expect(c.hours.days['fri'], ['13:00', '20:00']);
    expect(c.policy.firstBookingPct, 15);
    expect(c.policy.firstBookingCategories, contains('deep_cleaning'));
    expect(c.policy.morningDays, [0, 1, 2, 3]);
    expect(c.policy.freeCancelHours, 24);
    expect(c.policy.lateCancelFeePct, 50);
    expect(c.policy.rescheduleMinHours, 24);
    expect(c.policy.siteVisitMinutes, 45);
    expect(c.policy.maxCleaners, 5);
    // No confirmation note on the server yet: none.
    expect(c.confirmNote.en, isEmpty);
  });

  test('partners: rating, reviews, badges and listing are the API\'s', () {
    final c = liveCatalog();
    final sidra = c.partners.firstWhere(
      (p) => p.name.en == 'Sidra Cleaning Services',
    );
    expect(sidra.badges, ['verified']);
    expect(c.badges['verified']?.label.en, 'Verified by Cleany');
    expect(sidra.rating, 5);
    expect(c.shownPartners.first.name.en, 'Sidra Cleaning Services');
  });

  test('booking rules are the server\'s; what it lacks stays null', () {
    final c = buildCatalog(
      root: {
        'categories': const [],
        'booking': {
          'hours': {
            'sat': ['08:00', '20:00'],
            'fri': ['13:00', '20:00'],
          },
          'windows': [
            {'k': 'morning', 'from': '08:00', 'to': '12:00'},
          ],
          'leadMinutes': 90,
          'daysAhead': 14,
          'closedDays': [
            {'day': '2026-12-18', 'name': 'National Day'},
          ],
          'maxTypes': 3,
          'maxTypeHours': 6,
          'maxVisitHours': 9,
          'vatRate': 5,
        },
        'discounts': {
          'firstBooking': {'pct': 12},
          'morning': {
            'pct': 8,
            'days': ['sun'],
            'window': 'morning',
          },
        },
      },
      details: const [],
      companies: const [],
      now: DateTime.utc(2026, 11, 14),
    );
    final p = c.policy;
    expect(p.maxTypes, 3);
    expect(p.maxTypeHours, 6);
    expect(p.maxVisitHours, 9);
    expect(p.vatPct, 5);
    expect(p.closedDays, ['2026-12-18']);
    expect(p.firstBookingPct, 12);
    expect(p.morningOn(0, 'morning'), isTrue);
    expect(p.morningOn(1, 'morning'), isFalse);
    expect(c.hours.leadMinutes, 90);
    expect(c.hours.daysAhead, 14);
    // No field in the API: no number of the app's own.
    expect(p.maxCleaners, isNull);
    expect(p.rescheduleMinHours, isNull);
    expect(p.freeCancelHours, isNull);
    expect(p.lateCancelFeePct, isNull);
    expect(p.suppliesRate, isNull);

    final none = buildCatalog(
      root: const {'categories': []},
      details: const [],
      companies: const [],
      now: DateTime.utc(2026, 11, 14),
    );
    expect(none.windows, isEmpty);
    expect(none.policy.firstBookingPct, isNull);
    expect(none.policy.hasMorningOffer, isFalse);
    expect(none.policy.vatPct, isNull);
  });

  test('vatRate is a percent, as sent (5 = 5 %, 0.5 = 0.5 %)', () {
    expect(vatPctOf(0), 0);
    expect(vatPctOf(5), 5);
    expect(vatPctOf(0.5), 0.5);
    expect(vatPctOf(1), 1);
    expect(vatPctOf(null), isNull);
  });

  test('photos, icons, names and company details come from the API', () {
    final c = liveCatalog();
    // The category's photo, its focus, icon and tint: the API's.
    final res = c.lookOf('residential_cleaning')!;
    expect(res.img, startsWith('https://'));
    expect(res.icon, 'home');
    expect(res.tint, 0xFFB38446);
    expect(c.lookOf('pest_control')!.img, startsWith('https://'));

    // A form type's icon and name.
    expect(c.typeName('deep_kitchen')?.en, isNotEmpty);

    // Cleany's services: the API's names and hours; no photo of the app's
    // own when the API has none.
    final regular = c.serviceById('res_regular')!;
    expect(regular.name.en, 'Regular home cleaning');
    expect(regular.img, isNot(startsWith('svc-')));
    expect(regular.minHours, 2);
    // The type has no photo of its own, but its `featured` entry does:
    // the Home slide shows that one (not an empty card).
    expect(regular.img, contains('residential_cleaning'));
    expect(regular.pos, c.lookOf('residential_cleaning')!.pos);

    // A quoted category: its own name and photo.
    final ac = c.quoteById('ac_maintenance')!;
    expect(ac.name.en, 'AC Maintenance');
    expect(ac.img, startsWith('https://'));
    expect(c.cleany.materialsRate, 10);
  });

  test('a category with no photo, icon or tint: none, a neutral look', () {
    final c = buildCatalog(
      root: const {
        'categories': [
          {'key': 'x', 'family': 'f', 'name': 'X', 'pricing': 'quote'},
        ],
        'families': [
          {'key': 'f', 'name': 'F'},
        ],
      },
      companies: const [],
      now: DateTime.utc(2026, 11, 14),
    );
    final look = c.lookOf('x')!;
    expect(look.img, isNull);
    expect(look.icon, 'sparkle');
    expect(c.quoteById('x')!.img, isNull);
    expect(c.groups.single.sub.en, isEmpty);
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
