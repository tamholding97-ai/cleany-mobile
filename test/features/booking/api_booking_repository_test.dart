import 'dart:convert';
import 'dart:io';

import 'package:cleany/core/network/network_exception.dart';
import 'package:cleany/core/network/paged.dart';
import 'package:cleany/features/booking/data/datasources/booking_remote_data_source.dart';
import 'package:cleany/features/booking/data/repositories/api_booking_repository.dart';
import 'package:cleany/features/booking/domain/entities/booking_entities.dart';
import 'package:cleany/features/booking/domain/kit/booking_kit.dart';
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

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  late _Remote remote;
  late ApiBookingRepository repo;
  final now = DateTime.utc(2026, 11, 11, 9).millisecondsSinceEpoch;

  setUp(() {
    remote = _Remote();
    repo = ApiBookingRepository(
      remote: remote,
      catalog: _catalog(),
      customerId: () => 'u_m1',
      now: () => now,
    );
  });

  BookingPayload form() => BK.blank()
    ..['service'] = {
      'category': 'residential_cleaning',
      'types': ['res_regular'],
    }
    ..['property'] = {'property_type': 'apartment', 'rooms': 2, 'bathrooms': 1}
    ..['schedule'] = {
      'booking_type': 'scheduled',
      'date': '2026-11-15',
      'window': 'morning',
      'hours': <String, dynamic>{},
    }
    ..['customer'] = {
      'type': 'individual',
      'name': 'Mona',
      'mobile': '55123456',
      'email': 'mona@example.qa',
    }
    ..['location'] = {
      'area': 'the_pearl',
      'zone': '66',
      'street': 'Porto Arabia',
      'building_number': '9',
      'unit': '1204',
    }
    ..['review'] = {'payment': 'card', 'pricing': 'estimate'};

  test('the form maps onto POST /bookings', () {
    final body = repo.submitBody(form(), const SubmitOptions(idem: 'idem_1'));
    expect(body['category'], 'residential_cleaning');
    expect(body['types'], ['res_regular']);
    expect(body.containsKey('companyId'), isFalse);
    expect(body['schedule'], {
      'type': 'scheduled',
      'date': '2026-11-15',
      'window': 'morning',
    });
    expect((body['contact'] as Map)['phone'], '+974 5512 3456');
    expect((body['address'] as Map)['area'], 'the_pearl');
    expect(body['payment'], 'card_on_site');
    expect(body['idempotencyKey'], 'idem_1');
    expect(body['materials'], 'company');
  });

  test('a price comes from POST /estimate once it lands', () async {
    when(() => remote.estimate(any())).thenAnswer(
      (_) async => {
        'pricing': 'estimate',
        'lines': [
          {'k': 'res_regular', 'h': 3, 'n': 1, 'rate': 40, 'amount': 120},
        ],
        'workers': 1,
        'hours': 3,
        'services': 120,
        'materials': 30,
        'discount': {'kind': 'morning', 'pct': 10, 'amount': 12},
        'vat': 0,
        'total': 138,
      },
    );
    final p = form();
    repo.price(p, 'cleany', day: '2026-11-15', window: 'morning');
    await _settle();
    final price = repo
        .price(p, 'cleany', day: '2026-11-15', window: 'morning')
        .price!;
    expect(price.total, 138);
    expect(price.discount?.kind, 'morning');
    expect(price.supplies, 30);
  });

  test('the list and a quoted booking\'s detail', () async {
    when(() => remote.page(page: any(named: 'page'))).thenAnswer(
      (_) async => const Paged(
        items: [
          {
            'id': 'b1',
            'ref': 'CLN-40004',
            'status': 'quote_sent',
            'pricing': 'quote',
            'categoryKey': 'plumbing',
            'preferredDate': '2026-11-16',
            'timeWindow': 'afternoon',
            'startAt': null,
            'total': null,
            'company': 'Cleany',
          },
        ],
        total: 1,
        page: 1,
        hasMore: false,
      ),
    );
    when(() => remote.detail('b1')).thenAnswer(
      (_) async => {
        'booking': {
          'id': 'b1',
          'ref': 'CLN-40004',
          'status': 'quote_sent',
          'pricing': 'quote',
        },
        'quotes': {
          'initial': {
            'amount': 250,
            'min': 150,
            'max': 400,
            'status': 'approved',
          },
          'final': {
            'amount': 290,
            'materials': [
              {'name': 'Drain tray', 'qty': 1, 'price': 85, 'amount': 85},
            ],
            'labour': 180,
            'validUntil': '2026-11-14T09:00:00.000Z',
            'status': 'sent',
          },
        },
        'can': {'approveVisit': false, 'acceptFinal': true},
      },
    );
    when(() => remote.policy('b1')).thenAnswer((_) async => {});
    expect(repo.list(), isEmpty);
    await _settle();
    await _settle();
    final b = repo.list().single;
    expect(b.status, 'quote_sent');
    expect(b.category, 'plumbing');
    expect(b.providerId, 'cleany');
    expect(b.tentative, isTrue);
    expect(b.quote?.amount, 290);
    expect(b.quote?.status, 'sent');
    expect(b.initialQuote?.max, 400);
    expect(repo.tabOf(b), 'upcoming');
  });

  test('API error codes become the pages\' codes, message kept', () async {
    when(
      () => remote.reschedule(
        'b1',
        date: any(named: 'date'),
        window: any(named: 'window'),
      ),
    ).thenThrow(
      const BadRequestException(
        'That time was just taken.',
        errorCode: 'SLOT_TAKEN',
      ),
    );
    final r = await repo.rescheduleWindow(
      'b1',
      date: '2026-11-18',
      window: 'afternoon',
    );
    r.when(
      success: (_) => fail('should fail'),
      error: (e) {
        expect(e.errorCode, 'slot_taken');
        expect(e.message, 'That time was just taken.');
      },
    );
  });

  test('no card gateway: online payment and reviews say unavailable', () async {
    expect(repo.supportsOnlinePayment, isFalse);
    expect(repo.supportsReviews, isFalse);
    final r = await repo.checkout(form(), 'cleany');
    expect(r.isError, isTrue);
  });

  test('API statuses map to the app\'s', () {
    expect(appStatus('visit_approved'), 'reviewing');
    expect(appStatus('confirmed'), 'confirmed');
    expect(appStatus('quote_declined'), 'quote_declined');
    expect(appStatus('something_new'), 'received');
  });
}
