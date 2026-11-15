import 'dart:convert';
import 'dart:io';

import 'package:cleany/core/network/paged.dart';
import 'package:cleany/features/booking/data/datasources/booking_remote_data_source.dart';
import 'package:cleany/features/booking/data/repositories/api_booking_repository.dart';
import 'package:cleany/features/booking/domain/kit/booking_kit.dart';
import 'package:cleany/features/booking/presentation/providers/booking_providers.dart';
import 'package:cleany/features/bookings/presentation/widgets/booking_parts.dart';
import 'package:cleany/features/catalog/data/repositories/api_catalog_repository.dart';
import 'package:cleany/features/catalog/domain/entities/catalog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Remote extends Mock implements BookingRemoteDataSource {}

Catalog _catalog() {
  final live = jsonDecode(
    File('test/fixtures/api/catalog_live_2026-11-11.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  return buildCatalog(
    root: live['catalog'] as Map<String, dynamic>,
    details: [
      for (final d in live['categories'] as List) d as Map<String, dynamic>,
    ],
    companies: const [],
    now: DateTime.utc(2026, 11, 11),
  );
}

// Live CLN-40036 (15 Nov): a row of `GET /bookings` has no answers; its
// detail does.
const _row = {
  'id': 'b36',
  'ref': 'CLN-40036',
  'status': 'cancelled',
  'pricing': 'estimate',
  'categoryKey': 'residential_cleaning',
  'company': {'id': 'p1', 'name': 'Sidra Cleaning Services'},
  'services': [
    {'typeKey': 'res_regular', 'nameEn': 'Regular home cleaning'},
  ],
  'hours': 4,
  'workers': 2,
};

Map<String, dynamic> _detail() => {
  'booking': {
    ..._row,
    'category': {'key': 'residential_cleaning'},
    'answers': {
      'size': 0,
      'hours': <String, dynamic>{},
      'rooms': 3,
      'workers': 'auto',
      'bathrooms': 2,
      'equipment': 'cleany',
      'frequency': 'weekly',
      'materials': 'company',
      'wantsQuote': false,
      'propertyType': 'apartment',
    },
    'money': {
      'services': 376,
      'materials': 96,
      'subtotal': 472,
      'vat': 0,
      'total': 472,
    },
  },
  'lines': [
    {'typeKey': 'res_regular', 'hours': 1.5, 'rate': 37, 'amount': 111},
    {'typeKey': 'res_move', 'hours': 2.5, 'rate': 53, 'amount': 265},
  ],
  'team': [
    {'id': 't1', 'name': 'Rahul Nair', 'nameAr': 'راهول ناير'},
  ],
  'siteVisit': {
    'start': '2026-11-16T11:00:00.000Z',
    'status': 'done',
    'technician': 'Rahul Nair',
  },
};

Future<void> _settle() async {
  for (var i = 0; i < 4; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late _Remote remote;
  late ApiBookingRepository repo;

  setUp(() {
    remote = _Remote();
    repo = ApiBookingRepository(
      remote: remote,
      catalog: _catalog(),
      customerId: () => 'u1',
      now: () => DateTime.utc(2026, 11, 15, 15).millisecondsSinceEpoch,
    );
    when(
      () => remote.page(
        page: any(named: 'page'),
        pageSize: any(named: 'pageSize'),
        tab: any(named: 'tab'),
        sort: any(named: 'sort'),
      ),
    ).thenAnswer(
      (_) async =>
          const Paged(items: [_row], total: 1, page: 1, hasMore: false),
    );
    when(() => remote.payments(page: any(named: 'page'))).thenAnswer(
      (_) async => const Paged(items: [], total: 0, page: 1, hasMore: false),
    );
    when(() => remote.policy(any())).thenAnswer((_) async => {});
    when(() => remote.detail('b36')).thenAnswer((_) async => _detail());
  });

  tearDown(() => repo.dispose());

  test('QA A4: Book again from a row reads the answers first', () async {
    await repo.refresh();
    final b = repo.list().first;
    expect(b.form, isNull);
    final form = await rebookFormOf(repo, b);
    expect(form, isNotNull);
    final p = payloadFor(earlier: form);
    expect(BK.get(p, 'rooms'), 3);
    expect(BK.get(p, 'bathrooms'), 2);
    expect(BK.get(p, 'frequency'), 'weekly');
    expect(BK.get(p, 'materials'), 'cleany');
  });

  test('money.services / money.materials: the materials line', () async {
    repo.get('b36');
    await _settle();
    final b = repo.get('b36')!;
    expect(b.price?.supplies, 96);
    expect(b.money?.services, 376);
  });

  test('the site visit\'s technician in Arabic, from the team', () async {
    repo.get('b36');
    await _settle();
    final v = repo.get('b36')!.siteVisit!;
    expect(v.technician, 'Rahul Nair');
    expect(v.technicianIn(ar: true), 'راهول ناير');
    expect(v.technicianIn(ar: false), 'Rahul Nair');
  });

  group('GET /payments (QA A9)', () {
    Map<String, dynamic> cash(
      String id,
      num amount,
      String at, {
      String? booking = 'b1',
      String? shop,
      String ref = 'CLN-40012',
    }) => {
      'id': id,
      'source': shop != null ? 'shop' : 'booking',
      'bookingId': booking,
      'shopOrderId': shop,
      'ref': ref,
      'kind': 'charge',
      'method': 'cash',
      'amount': amount,
      'status': 'succeeded',
      'createdAt': at,
    };

    test('a Shop order is its own row, with its reference', () {
      final list = paymentsFromJson([
        cash(
          's1',
          42,
          '2026-11-15T13:44:57.999Z',
          booking: null,
          shop: 'o142',
          ref: 'CS-2026-0142',
        ),
        cash(
          's2',
          26,
          '2026-11-15T14:00:00.000Z',
          booking: null,
          shop: 'o144',
          ref: 'CS-2026-0144',
        ),
        cash('p1', 300, '2026-11-15T08:54:58.907Z'),
      ], userId: 'u1');
      expect(list, hasLength(3));
      final shop = list.where((p) => p.shopOrderId != null).toList();
      expect(shop.map((p) => p.ref), ['CS-2026-0142', 'CS-2026-0144']);
      expect(shop.map((p) => p.amount), [42, 26]);
    });

    test('several cash collections: each one kept for the receipt', () {
      final list = paymentsFromJson([
        cash('p2', 172, '2026-11-15T08:58:57.409Z'),
        cash('p1', 300, '2026-11-15T08:54:58.907Z'),
      ], userId: 'u1');
      final p = list.single;
      expect(p.amount, 472);
      expect(p.parts.map((x) => x.amount), [300, 172]);
      expect(
        p.parts.first.at,
        DateTime.utc(2026, 11, 15, 8, 54, 58, 907).millisecondsSinceEpoch,
      );
    });
  });

  // Last check: the rebooked review said "Property size 0 m²" (the API
  // keeps `size: 0` when it wasn't asked).
  test('a 0 size from the API isn\'t an answer', () {
    final form = formFromAnswers(const {}, const {
      'size': 0,
      'rooms': 3,
      'floors': 0,
    }, category: 'residential_cleaning');
    expect(BK.get(form, 'size'), isNull);
    expect(BK.get(form, 'floors'), isNull);
    expect(BK.get(form, 'rooms'), 3);
  });

  test('a partner\'s booking: its company, never "Cleany confirms"', () {
    const live =
        'Cleany confirms the arrival time; the price stays as estimated '
        'unless the job turns out different';
    expect(
      BK.forCompany(live, 'Sidra Cleaning Services', cleany: false),
      startsWith('Sidra Cleaning Services confirms the arrival time'),
    );
    expect(BK.forCompany(live, 'Cleany', cleany: true), live);
    expect(
      BK.forCompany('{company} confirms it.', 'Sidra', cleany: false),
      'Sidra confirms it.',
    );
  });
}
