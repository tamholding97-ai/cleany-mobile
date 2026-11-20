import 'dart:convert';
import 'dart:io';

import 'package:cleany/core/network/network_exception.dart';
import 'package:cleany/core/network/paged.dart';
import 'package:cleany/features/booking/data/datasources/booking_remote_data_source.dart';
import 'package:cleany/features/booking/data/repositories/api_booking_repository.dart';
import 'package:cleany/features/booking/domain/entities/booking_entities.dart';
import 'package:cleany/features/booking/domain/kit/booking_kit.dart';
import 'package:cleany/features/booking/domain/services/booking_engine.dart';
import 'package:cleany/features/catalog/data/repositories/api_catalog_repository.dart';
import 'package:cleany/features/catalog/domain/entities/catalog.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/live_api.dart';

import 'package:mocktail/mocktail.dart';

class _Remote extends Mock implements BookingRemoteDataSource {}

Catalog _catalog({Map<String, dynamic>? policy}) {
  final live = jsonDecode(
    File('test/fixtures/api/catalog_live_2026-11-11.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final root = live['catalog'] as Map<String, dynamic>;
  if (policy != null) (root['booking'] as Map)['policy'] = policy;
  return buildCatalog(
    root: root,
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

  group('step 3, where', () {
    test('another address sends the map pin, never a Google Maps link', () {
      final p = form();
      (p['location'] as Map)['map'] = '25.371,51.551';
      (p['location'] as Map)['access'] = 'Gate 4';
      final body = repo.submitBody(p, const SubmitOptions(idem: 'k'));
      final address = body['address'] as Map;
      expect([address['lat'], address['lng']], [25.371, 51.551]);
      expect(address.containsKey('mapLink'), isFalse);
      expect(address['notes'], 'Gate 4');
      expect(body.containsKey('addressId'), isFalse);
    });

    test('a saved address sends its id, and this visit\'s notes', () {
      final p = form();
      (p['location'] as Map)['access'] = 'Gate 4, call on arrival';
      final body = repo.submitBody(
        p,
        const SubmitOptions(addressId: 'a1', idem: 'k'),
      );
      expect(body['addressId'], 'a1');
      expect(body.containsKey('address'), isFalse);
      // No field next to addressId for them (C104): with the instructions.
      expect('${body['instructions']}', contains('Gate 4, call on arrival'));
    });
  });

  test('a day with no window open: "no team" when the team is why for any '
      '(mixed with full ones, QA r3)', () {
    WindowInfo w(bool ok, String? reason) => WindowInfo(
      k: 'x',
      span: const [0, 60],
      ok: ok,
      reason: reason,
      promo: false,
    );
    final mixed = dayInfoOf('2026-11-16', [
      w(false, 'full'),
      w(false, 'no_team'),
    ]);
    expect([mixed.any, mixed.noTeam], [false, true]);
    final full = dayInfoOf('2026-11-16', [w(false, 'full'), w(false, 'full')]);
    expect(full.noTeam, isFalse);
    final open = dayInfoOf('2026-11-16', [w(true, null), w(false, 'no_team')]);
    expect([open.any, open.noTeam], [true, false]);
  });

  test('an Immediate booking is priced without a date or window (no '
      'morning offer the booking won\'t get, QA r3)', () {
    final p = form();
    (p['schedule'] as Map)['booking_type'] = 'immediate';
    final body = repo.estimateBodyForTest(
      p,
      'cleany',
      day: '2026-11-16',
      window: 'morning',
    );
    expect(body.containsKey('date'), isFalse);
    expect(body.containsKey('window'), isFalse);
    final later = repo.estimateBodyForTest(
      form(),
      'cleany',
      day: '2026-11-16',
      window: 'morning',
    );
    expect([later['date'], later['window']], ['2026-11-16', 'morning']);
  });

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
    // Cash only for now (the owner's decision), whatever an old draft says.
    expect(body['payment'], 'cash');
    expect(body['idempotencyKey'], 'idem_1');
    expect(body['materials'], 'company');
    expect(body['propertyType'], 'apartment');
    expect((body['address'] as Map)['propertyType'], 'apartment');
    expect((body['contact'] as Map).containsKey('company'), isFalse);
  });

  test('every answer goes as its own field, not in the instructions', () {
    final p = form()
      ..['service'] = {
        'category': 'plumbing',
        'types': ['leak_repair'],
        'description': 'Water under the sink',
        'started': 'days',
        'urgency': 'soon',
        'problem_location': ['kitchen'],
        'required_services': <String>[],
      }
      ..['property'] = {'property_type': 'villa', 'frequency': 'weekly'}
      ..['extras'] = {
        'instructions': 'Ring twice',
        'equipment': 'customer',
        'materials': 'cleany',
        'workers': '2',
      }
      ..['customer'] = {
        'type': 'business',
        'name': 'Mona',
        'mobile': '55123456',
        'company': 'Doha Towers LLC',
      }
      ..['location'] = {
        'area': 'the_pearl',
        'zone': '66',
        'street': '360',
        'building_number': '9',
        'building_name': 'Tower 9',
        'unit': '1204',
        'map': '25.37012,51.55130',
      }
      ..['review'] = {
        'payment': 'cash',
        'pricing': 'quote',
        'tax_number': '300123',
      };
    final body = repo.submitBody(
      p,
      const SubmitOptions(idem: 'k', termsVersion: 3),
    );
    expect(body['description'], 'Water under the sink');
    expect(body['started'], 'days');
    expect(body['urgency'], 'soon');
    expect(body['problemLocation'], 'kitchen');
    expect(body.containsKey('requiredServices'), isFalse);
    expect(body['propertyType'], 'villa');
    expect(body['frequency'], 'weekly');
    expect(body['equipment'], 'customer');
    expect(body['workers'], 2);
    expect(body['wantsQuote'], isTrue);
    expect(body['instructions'], 'Ring twice');
    expect(body['taxNumber'], '300123');

    // Several places (QA r2): the first in problemLocation, all of them in
    // the description; never folded into "whole".
    (p['service'] as Map)['problem_location'] = ['kitchen', 'bathroom'];
    final two = repo.submitBody(p, const SubmitOptions(idem: 'k2'));
    expect(two['problemLocation'], 'kitchen');
    expect(two['description'], startsWith('Water under the sink'));
    expect(two['description'], contains('Kitchen'));
    expect(two['description'], contains('Bathroom'));
    expect(body['termsVersion'], 3);
    expect(body['contact'], {
      'type': 'business',
      'name': 'Mona',
      'phone': '+974 5512 3456',
      'business': 'Doha Towers LLC',
      'vat': '300123',
    });
    final address = body['address'] as Map;
    expect(address['buildingName'], 'Tower 9');
    expect(address['building'], '9');
    expect(address['lat'], 25.37012);
    expect(address['lng'], 51.5513);
    expect(address['propertyType'], 'villa');
  });

  test('a saved address goes as addressId; facility numbers as numbers', () {
    final p = form()
      ..['service'] = {
        'category': 'facility_management',
        'types': ['fm_full'],
        'required_services': ['cleaning', 'hvac'],
        'contract': 'yearly',
        'problem_location': <String>[],
      }
      ..['property'] = {
        'facility_type': 'compound',
        'total_area': '12000',
        'floors': '4',
        'facility_units': '80',
      };
    final body = repo.submitBody(
      p,
      const SubmitOptions(addressId: 'a1', idem: 'k'),
    );
    expect(body['addressId'], 'a1');
    expect(body.containsKey('address'), isFalse);
    expect(body['requiredServices'], ['cleaning', 'hvac']);
    expect(body['contract'], 'yearly');
    expect(body['facilityType'], 'compound');
    expect(body['totalArea'], 12000);
    expect(body['floors'], 4);
    expect(body['facilityUnits'], 80);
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
    when(
      () => remote.page(
        page: any(named: 'page'),
        pageSize: any(named: 'pageSize'),
        tab: any(named: 'tab'),
        sort: any(named: 'sort'),
      ),
    ).thenAnswer(
      // Page 1 of each tab: the request is in Upcoming only.
      (inv) async => inv.namedArguments[#tab] != 'upcoming'
          ? const Paged(items: [], total: 0, page: 1, hasMore: false)
          : const Paged(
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
                  'company': {
                    'id': 'c0',
                    'kind': 'cleany',
                    'nameEn': 'Cleany',
                    'nameAr': 'كليني',
                  },
                  'companyName': 'Cleany',
                  'services': [
                    {
                      'typeKey': 'leak_repair',
                      'nameEn': 'Leak repair',
                      'nameAr': 'إصلاح التسرب',
                    },
                  ],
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
    when(() => remote.payments(page: any(named: 'page'))).thenAnswer(
      (_) async => const Paged(items: [], total: 0, page: 1, hasMore: false),
    );
    expect(repo.list(), isEmpty);
    await _settle();
    await _settle();
    // A row says enough for the list: its detail is read when opened.
    verifyNever(() => remote.detail('b1'));
    // Page 1 of each tab, never every page.
    verifyNever(
      () => remote.page(
        page: 2,
        pageSize: any(named: 'pageSize'),
        tab: any(named: 'tab'),
        sort: any(named: 'sort'),
      ),
    );
    expect(repo.list().single.types, ['leak_repair']);
    // No `hours` from the API on a quotation: the app's working length
    // isn't presented as the API's.
    expect(repo.list().single.hoursSent, isFalse);
    repo.get('b1');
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

  test(
    'no card gateway: online payment says unavailable; reviews are on',
    () async {
      expect(repo.supportsOnlinePayment, isFalse);
      expect(repo.supportsReviews, isTrue);
      final r = await repo.checkout(form(), 'cleany');
      expect(r.isError, isTrue);
    },
  );

  test('rating a visit: the body, the review kept, the codes', () async {
    when(
      () => remote.review(
        'b1',
        rating: any(named: 'rating'),
        tags: any(named: 'tags'),
        comment: any(named: 'comment'),
      ),
    ).thenAnswer(
      (_) async => {
        'review': {
          'rating': 5,
          'tags': ['On time'],
          'comment': 'Great team',
          'status': 'published',
        },
        'can': {'review': false},
      },
    );
    when(() => remote.detail('b1')).thenThrow(
      const BadRequestException('Not found', errorCode: 'BOOKING_NOT_FOUND'),
    );
    final r = await repo.submitReview(
      'b1',
      rating: 5,
      tags: const ['On time'],
      comment: 'Great team',
    );
    expect(r.isSuccess, isTrue);
    verify(
      () => remote.review(
        'b1',
        rating: 5,
        tags: const ['On time'],
        comment: 'Great team',
      ),
    ).called(1);

    when(
      () => remote.review(
        'b2',
        rating: any(named: 'rating'),
        tags: any(named: 'tags'),
        comment: any(named: 'comment'),
      ),
    ).thenThrow(
      const BadRequestException('Rated already', errorCode: 'ALREADY_REVIEWED'),
    );
    final again = await repo.submitReview('b2', rating: 4);
    expect(
      again.when(success: (_) => null, error: (e) => e.errorCode),
      'already_reviewed',
    );
  });

  test('a review from the detail; pending is the app\'s moderation', () {
    final r = reviewFromJson(
      {'rating': 4, 'comment': 'See https://x', 'status': 'pending'},
      'b1',
      now: 0,
    );
    expect(r?.rating, 4);
    expect(r?.status, 'pending_moderation');
    expect(reviewFromJson(const {}, 'b1', now: 0), isNull);
  });

  test('GET /payments: one per booking, refunds on it, receipts', () {
    // The spec's example row, plus a refund and a card on site.
    final list = paymentsFromJson([
      {
        'id': 'p1',
        'bookingId': 'b1',
        'ref': 'CLN-40012',
        'kind': 'charge',
        'method': 'cash',
        'amount': 135,
        'status': 'succeeded',
        'createdAt': '2026-11-15T11:02:00.000Z',
      },
      {
        'id': 'p2',
        'bookingId': 'b1',
        'ref': 'CLN-40012',
        'kind': 'refund',
        'method': 'cash',
        'amount': -35,
        'status': 'succeeded',
        'createdAt': '2026-11-16T11:02:00.000Z',
      },
      {
        'id': 'p3',
        'bookingId': 'b2',
        'ref': 'CLN-40013',
        'kind': 'charge',
        'method': 'card_on_site',
        'amount': 80,
        'status': 'pending',
        'createdAt': '2026-11-17T08:00:00.000Z',
      },
    ], userId: 'u_m1');
    expect(list.map((p) => p.id), ['p1', 'p3']);
    final cash = list.first;
    expect(cash.method, 'cash');
    expect(cash.status, 'collected');
    expect(cash.receiptNo, 'CLN-40012');
    expect(cash.refunds.single.amount, 35);
    expect(cash.refunds.single.status, 'done');
    final card = list.last;
    expect(card.method, 'card_on_site');
    expect(card.status, 'due');
    expect(card.receiptNo, isNull);
  });

  test('GET /payments: several cash collections on one booking add up '
      '(QA r5: CLN-40004 100 + 20 + 30 showed 30)', () {
    Map<String, dynamic> cash(String id, num amount, String at) => {
      'id': id,
      'bookingId': 'b4',
      'ref': 'CLN-40004',
      'kind': 'charge',
      'method': 'cash',
      'amount': amount,
      'status': 'succeeded',
      'createdAt': at,
    };
    final list = paymentsFromJson([
      cash('p9', 30, '2026-11-15T12:00:00.000Z'),
      cash('p8', 20, '2026-11-15T11:00:00.000Z'),
      cash('p7', 100, '2026-11-15T10:00:00.000Z'),
    ], userId: 'u_m1');
    expect(list, hasLength(1));
    expect(list.single.amount, 150);
    expect(list.single.status, 'collected');
  });

  test('availability asks for the visit the server prices, not the kit\'s '
      'team (A-1: Cleany res_move 1 × 6 h, not 2 × 4 h)', () async {
    when(() => remote.estimate(any())).thenAnswer(
      (_) async => {
        'pricing': 'estimate',
        'lines': [
          {'k': 'res_move', 'h': 6, 'n': 1, 'rate': 65, 'amount': 390},
        ],
        'workers': 1,
        'maxWorkers': 1,
        'hours': 6,
        'services': 390,
        'materials': 0,
        'vat': 0,
        'total': 390,
      },
    );
    when(
      () => remote.availability(
        companyId: any(named: 'companyId'),
        types: any(named: 'types'),
        hours: any(named: 'hours'),
        teamSize: any(named: 'teamSize'),
        days: any(named: 'days'),
      ),
    ).thenAnswer((_) async => {'days': <Object>[]});
    final p = form();
    (p['service'] as Map)['types'] = ['res_move'];
    (p['property'] as Map)['rooms'] = 3;
    // Until the estimate is in, nothing is asked and the times wait.
    expect(repo.availabilityPending(p, 'cleany'), isTrue);
    expect(repo.windows(p, '2026-11-16', 'cleany'), isEmpty);
    verifyNever(
      () => remote.availability(
        companyId: any(named: 'companyId'),
        types: any(named: 'types'),
        hours: any(named: 'hours'),
        teamSize: any(named: 'teamSize'),
        days: any(named: 'days'),
      ),
    );
    await _settle();
    repo.windows(p, '2026-11-16', 'cleany');
    await _settle();
    verify(
      () => remote.availability(
        companyId: null,
        types: ['res_move'],
        hours: 6,
        teamSize: 1,
        days: any(named: 'days'),
      ),
    ).called(1);
    expect(repo.availabilityPending(p, 'cleany'), isFalse);
  });

  test('C127: an Immediate booking asks /availability with bookingType '
      'immediate (no morning promo then)', () async {
    when(() => remote.estimate(any())).thenAnswer(
      (_) async => {
        'pricing': 'estimate',
        'lines': <Object>[],
        'workers': 1,
        'hours': 3,
        'services': 120,
        'materials': 0,
        'vat': 0,
        'total': 120,
      },
    );
    when(
      () => remote.availability(
        companyId: any(named: 'companyId'),
        types: any(named: 'types'),
        hours: any(named: 'hours'),
        teamSize: any(named: 'teamSize'),
        days: any(named: 'days'),
        bookingType: any(named: 'bookingType'),
      ),
    ).thenAnswer((_) async => {'days': <Object>[]});
    final p = form();
    (p['schedule'] as Map)['booking_type'] = 'immediate';
    repo.windows(p, '2026-11-16', 'cleany');
    await _settle();
    repo.windows(p, '2026-11-16', 'cleany');
    await _settle();
    verify(
      () => remote.availability(
        companyId: null,
        types: ['res_regular'],
        hours: 3,
        teamSize: 1,
        days: any(named: 'days'),
        bookingType: 'immediate',
      ),
    ).called(1);
  });

  test('C153: longer than one visit (quote: big): no free times asked, '
      'nothing pending', () async {
    when(() => remote.estimate(any())).thenAnswer(
      (_) async => {
        'pricing': 'quote',
        'quote': 'big',
        'workers': 1,
        'hours': 27,
        'maxWorkers': 1,
        'total': 0,
      },
    );
    final p = form();
    (p['service'] as Map)['types'] = ['res_regular', 'res_move'];
    repo.price(p, 'cleany');
    await _settle();
    expect(repo.visitTooLong(p, 'cleany'), isTrue);
    expect(repo.availabilityPending(p, 'cleany'), isFalse);
    expect(repo.windows(p, '2026-11-16', 'cleany'), isEmpty);
    verifyNever(
      () => remote.availability(
        companyId: any(named: 'companyId'),
        types: any(named: 'types'),
        hours: any(named: 'hours'),
        teamSize: any(named: 'teamSize'),
        days: any(named: 'days'),
        bookingType: any(named: 'bookingType'),
      ),
    );
  });

  test('a quoted repair asks for the site visit\'s length from the policy '
      '(A-7)', () async {
    when(
      () => remote.availability(
        companyId: any(named: 'companyId'),
        types: any(named: 'types'),
        hours: any(named: 'hours'),
        teamSize: any(named: 'teamSize'),
        days: any(named: 'days'),
      ),
    ).thenAnswer((_) async => {'days': <Object>[]});
    final r = ApiBookingRepository(
      remote: remote,
      catalog: _catalog(policy: {'siteVisitMinutes': 45}),
      customerId: () => 'u_m1',
      now: () => now,
    );
    final p = BK.blank()
      ..['service'] = {
        'category': 'plumbing',
        'types': ['pl_leak'],
      };
    r.windows(p, '2026-11-16', 'cleany');
    await _settle();
    verify(
      () => remote.availability(
        companyId: null,
        types: ['pl_leak'],
        hours: 0.75,
        teamSize: 1,
        days: any(named: 'days'),
      ),
    ).called(1);
  });

  test('API statuses map to the app\'s', () {
    expect(appStatus('visit_approved'), 'visit_approved');
    expect(appStatus('confirmed'), 'confirmed');
    expect(appStatus('quote_declined'), 'quote_declined');
    // Unknown: a neutral "Updated", never "Request received" (A-10).
    expect(appStatus('something_new'), 'updated');
    expect(appStatus(null), 'received');
  });

  test('an unknown status keeps the server\'s statusLabel (A-10)', () {
    final b = repo.detailForTest({
      'booking': {
        'id': 'bx',
        'ref': 'CLN-49999',
        'status': 'on_hold',
        'statusLabel': 'On hold',
        'pricing': 'estimate',
        'category': {'key': 'residential_cleaning'},
        'preferredDate': '2026-11-20',
        'timeWindow': 'morning',
      },
    });
    expect(b.status, 'updated');
    expect(b.statusLabel, 'On hold');
  });

  test('a Bookings tab reads its own pages, by the API\'s tab', () async {
    Map<String, dynamic> row(String id) => {
      'id': id,
      'ref': 'CLN-$id',
      'status': 'confirmed',
      'pricing': 'fixed',
      'categoryKey': 'residential_cleaning',
      'preferredDate': '2026-11-16',
      'timeWindow': 'morning',
      'total': 120,
      'company': 'Cleany',
    };
    when(
      () => remote.page(page: 1, pageSize: 20, tab: 'upcoming', sort: 'date'),
    ).thenAnswer(
      (_) async => Paged(
        items: [row('b1'), row('b2')],
        total: 3,
        page: 1,
        hasMore: true,
      ),
    );
    when(
      () => remote.page(page: 2, pageSize: 20, tab: 'upcoming', sort: 'date'),
    ).thenAnswer(
      (_) async => Paged(items: [row('b3')], total: 3, page: 2, hasMore: false),
    );
    when(() => remote.detail(any())).thenThrow(const NoInternetException());

    final first = (await repo.tabPage('upcoming')).dataOrNull!;
    expect([for (final b in first.items) b.id], ['b1', 'b2']);
    expect(first.hasMore, isTrue);
    expect(first.total, 3);
    final second = (await repo.tabPage('upcoming', page: 2)).dataOrNull!;
    expect([for (final b in second.items) b.id], ['b3']);
    expect(second.hasMore, isFalse);
    // Rows are kept: a card reads its freshest copy without a request.
    expect(repo.peek('b3')?.ref, 'CLN-b3');
    // Past is newest first.
    when(() => remote.page(page: 1, pageSize: 20, tab: 'past', sort: 'newest'))
        .thenAnswer(
          (_) async =>
              const Paged(items: [], total: 0, page: 1, hasMore: false),
        );
    expect((await repo.tabPage('past')).dataOrNull!.items, isEmpty);
  });

  test('the step-1 statuses all have a place', () {
    expect(appStatus('visit_approval'), 'visit_approval');
    expect(appStatus('visit_approved'), 'visit_approved');
    expect(appStatus('visit_scheduled'), 'visit_scheduled');
    expect(appStatus('inspected'), 'inspected');
    expect(appStatus('reviewing'), 'reviewing');
    expect(appStatus('unable'), 'unable');
  });

  test(
    'a row: the company object, services, times, address and counts',
    () async {
      when(
        () => remote.page(page: 1, pageSize: 20, tab: 'past', sort: 'newest'),
      ).thenAnswer(
        (_) async => const BookingsPaged(
          items: [
            {
              'id': 'b9',
              'ref': 'CLN-40002',
              'status': 'completed',
              'pricing': 'estimate',
              'categoryKey': 'deep_cleaning',
              'preferredDate': '2026-11-10',
              'timeWindow': 'afternoon',
              'startAt': '2026-11-10T10:00:00.000Z',
              'endAt': '2026-11-10T14:00:00.000Z',
              'arrivedAt': '2026-11-10T10:05:00.000Z',
              'completedAt': '2026-11-10T13:50:00.000Z',
              'total': 504,
              'company': {
                'id': '5a1d0000-0000-4000-8000-000000000001',
                'kind': 'partner',
                'nameEn': 'Sidra Cleaning Services',
                'nameAr': 'سدرة لخدمات التنظيف',
              },
              'companyName': 'Sidra Cleaning Services',
              'services': [
                {
                  'typeKey': 'deep_home',
                  'nameEn': 'Deep cleaning',
                  'nameAr': 'التنظيف العميق',
                },
              ],
              'hours': 4,
              'workers': 2,
              'address': {
                'area': {'key': 'the_pearl', 'nameEn': 'The Pearl'},
                'zone': '66',
                'street': 'Porto Arabia',
                'building': '9',
              },
              'reviewed': true,
              'cancelRequest': null,
            },
          ],
          total: 1,
          page: 1,
          hasMore: false,
          counts: {'upcoming': 3, 'active': 1, 'past': 4},
        ),
      );
      final b = (await repo.tabPage('past')).dataOrNull!.items.single;
      expect(b.providerId, '5a1d0000-0000-4000-8000-000000000001');
      expect(b.companyName, 'Sidra Cleaning Services');
      // Both languages, for a company or service the catalogue doesn't list.
      expect(b.companyNames?.ar, 'سدرة لخدمات التنظيف');
      expect(b.lines.single.name?.en, 'Deep cleaning');
      expect(b.types, ['deep_home']);
      expect(b.hours, 4);
      expect(b.cleaners, 2);
      expect(b.address.area, 'pearl');
      expect(b.address.zone, '66');
      expect(
        b.arrivedAt,
        DateTime.utc(2026, 11, 10, 10, 5).millisecondsSinceEpoch,
      );
      expect(b.completedAt, isNotNull);
      expect(b.end, DateTime.utc(2026, 11, 10, 14).millisecondsSinceEpoch);
      // Rated already: no prompt, and no detail read for it.
      expect(b.reviewId, isNotNull);
      verifyNever(() => remote.detail(any()));
      // The server's tab and counts.
      expect(repo.tabOf(b), 'past');
      expect(repo.tabCounts, {'upcoming': 3, 'active': 1, 'past': 4});
    },
  );

  test('a row with a cancellation request waiting', () async {
    when(
      () => remote.page(page: 1, pageSize: 20, tab: 'upcoming', sort: 'date'),
    ).thenAnswer(
      (_) async => const Paged(
        items: [
          {
            'id': 'b8',
            'ref': 'CLN-1',
            'status': 'confirmed',
            'categoryKey': 'deep_cleaning',
            'preferredDate': '2026-11-16',
            'timeWindow': 'morning',
            'company': {'id': 'x', 'kind': 'partner', 'nameEn': 'X'},
            'cancelRequest': {
              'reason': 'plans',
              'fee': 0,
              'status': 'pending',
              'createdAt': '2026-11-11T08:00:00.000Z',
            },
          },
        ],
        total: 1,
        page: 1,
        hasMore: false,
      ),
    );
    final b = (await repo.tabPage('upcoming')).dataOrNull!.items.single;
    expect(b.cancelRequest?.status, 'pending');
    expect(b.cancelRequest?.reason, 'plans');
    expect(b.cancelRequest?.free, isTrue);
  });

  test('the detail: answers, money, lines, team, files, due, events', () async {
    when(() => remote.detail('d1')).thenAnswer(
      (_) async => {
        'booking': {
          'id': 'd1',
          'ref': 'CLN-40010',
          'status': 'completed',
          'pricing': 'estimate',
          'category': {'key': 'deep_cleaning'},
          'preferredDate': '2026-11-10',
          'timeWindow': 'morning',
          'startAt': '2026-11-10T06:00:00.000Z',
          'endAt': '2026-11-10T10:00:00.000Z',
          'timeConfirmedAt': '2026-11-09T08:00:00.000Z',
          'onTheWayAt': '2026-11-10T05:30:00.000Z',
          'arrivedAt': '2026-11-10T06:02:00.000Z',
          'startedAt': '2026-11-10T06:05:00.000Z',
          'completedAt': '2026-11-10T09:55:00.000Z',
          'rescheduled': 1,
          'workers': 2,
          'hours': 4,
          'answers': {
            'rooms': 3,
            'bathrooms': 2,
            'workers': 2,
            'materials': 'company',
            'wantsQuote': false,
            'propertyType': 'apartment',
            'frequency': 'weekly',
            'equipment': 'cleany',
          },
          'address': {
            'area': {'key': 'the_pearl', 'nameEn': 'The Pearl'},
            'zone': '66',
            'street': '360',
            'building': '9',
            'buildingName': 'Tower 9',
            'floor': '12',
            'unit': '1204',
            'lat': 25.37,
            'lng': 51.55,
            'notes': 'Call on arrival',
          },
          'contact': {
            'type': 'business',
            'name': 'Mona',
            'phone': '+97455123456',
            'business': 'Doha Towers',
            'vat': '300123',
          },
          'instructions': 'Focus on the kitchen',
          'money': {
            'subtotal': 520,
            'discountKind': 'first',
            'discount': 52,
            'vat': 0,
            'total': 468,
            'paymentMethod': 'cash',
            'paymentStatus': 'outstanding',
            'collected': 400,
            'balance': 68,
          },
        },
        'lines': [
          {
            'typeKey': 'deep_home',
            'nameEn': 'Deep cleaning',
            'hours': 4,
            'rate': 65,
            // 440 of services in a 520 subtotal: 80 of materials.
            'amount': 440,
            'done': true,
          },
        ],
        'company': {
          'id': 'p1',
          'kind': 'partner',
          'nameEn': 'Sidra',
          'nameAr': 'سدرة',
        },
        'team': [
          {'name': 'Maria Santos', 'nameAr': 'ماريا', 'jobTitle': 'Cleaner'},
        ],
        'cancellation': null,
        'files': [
          {
            'id': 'f1',
            'kind': 'image',
            'name': 'a.webp',
            'url': '/api/v1/bookings/d1/files/f1',
          },
        ],
        'finishPhotos': [
          {
            'id': 'f2',
            'kind': 'image',
            'name': 'done.webp',
            'url': '/api/v1/bookings/d1/files/f2',
          },
        ],
        'due': {'amount': 68, 'reason': 'outstanding', 'expiresAt': null},
        'reviewUntil': '2026-12-10T09:55:00.000Z',
        'events': [
          {
            'kind': 'status',
            'status': 'received',
            'note': null,
            'createdAt': '2026-11-08T08:00:00.000Z',
          },
          {
            'kind': 'status',
            'status': 'confirmed',
            'note': 'See you at 9',
            'createdAt': '2026-11-09T08:00:00.000Z',
          },
        ],
        'can': {'review': true, 'receipt': false},
        'review': null,
      },
    );
    when(() => remote.policy(any())).thenAnswer((_) async => {});
    when(
      () => remote.page(
        page: any(named: 'page'),
        pageSize: any(named: 'pageSize'),
        tab: any(named: 'tab'),
        sort: any(named: 'sort'),
      ),
    ).thenAnswer(
      (_) async => const Paged(items: [], total: 0, page: 1, hasMore: false),
    );
    when(() => remote.payments(page: any(named: 'page'))).thenAnswer(
      (_) async => const Paged(items: [], total: 0, page: 1, hasMore: false),
    );
    repo.get('d1');
    await _settle();
    await _settle();
    final b = repo.get('d1')!;
    // The form's answers, read back as the form's own.
    expect(BK.get(b.form, 'rooms'), 3);
    expect(BK.get(b.form, 'frequency'), 'weekly');
    expect(BK.get(b.form, 'property_type'), 'apartment');
    expect(BK.get(b.form, 'materials'), 'cleany');
    expect(BK.get(b.form, 'company'), 'Doha Towers');
    expect(BK.get(b.form, 'tax_number'), '300123');
    expect(b.providerId, 'p1');
    expect(b.address.buildingName, 'Tower 9');
    expect(b.address.floor, '12');
    expect(b.address.lat, 25.37);
    expect(b.notes.access, 'Call on arrival');
    expect(b.customer?.company, 'Doha Towers');
    expect(b.rescheduled, 1);
    expect(b.onWayAt, isNotNull);
    expect(b.timeConfirmedAt, isNotNull);
    // The money and each service's line.
    expect(b.price?.total, 468);
    expect(b.price?.discount?.amount, 52);
    expect(b.price?.lines.single.rate, 65);
    // Every money line: the materials (the subtotal's rest) too (QA r3).
    expect(b.price?.supplies, 80);
    expect(b.money?.collected, 400);
    expect(b.money?.balance, 68);
    expect(repo.dueFor(b)?.amount, 68);
    expect(b.due?.reason, 'outstanding');
    expect(repo.teamOf(b).single.jobTitle, 'Cleaner');
    expect(repo.teamOf(b).single.name.ar, 'ماريا');
    // A real, opaque colour for the avatar (QA r5: was an index 0-5).
    expect(repo.teamOf(b).single.tone >> 24, 0xFF);
    expect(b.files.single.url, '/api/v1/bookings/d1/files/f1');
    expect(b.finishPhotos.single.id, 'f2');
    expect(b.history.map((h) => h.status), ['received', 'confirmed']);
    expect(b.history.last.note, 'See you at 9');
    expect(b.canReview, isTrue);
    expect(b.reviewUntil, isNotNull);
  });

  test('quotes.final in full; an expired one has no Accept', () async {
    Map<String, dynamic> detail({required bool expired}) => {
      'booking': {
        'id': 'q1',
        'ref': 'CLN-40004',
        'status': 'quote_sent',
        'pricing': 'quote',
        'categoryKey': 'ac_maintenance',
      },
      'quotes': {
        'initial': null,
        'final': {
          'amount': 290,
          'issue': 'Blocked drain line',
          'work': ['Clear the drain line', 'Replace the tray'],
          'materials': [
            {'name': 'Drain tray', 'qty': 2, 'price': 42.5, 'amount': 85},
          ],
          'parts': [],
          'labour': 180,
          'duration': {'value': 3, 'unit': 'hours'},
          'validUntil': '2026-11-14T09:00:00.000Z',
          'expired': expired,
          'status': 'sent',
          'sentAt': '2026-11-11T09:00:00.000Z',
          'decidedAt': null,
          'declineReason': null,
        },
      },
      'siteVisit': {
        'status': 'done',
        'technician': 'Rahul Nair',
        'issue': 'Blocked drain line',
        'findings': 'The drain tray is cracked.',
        'photos': [
          {'id': 'p1', 'kind': 'image', 'url': '/api/v1/bookings/q1/files/p1'},
        ],
      },
      'can': {'acceptFinal': !expired, 'declineFinal': !expired},
    };
    when(() => remote.detail('q1'))
        .thenAnswer((_) async => detail(expired: false));
    when(() => remote.policy(any())).thenAnswer((_) async => {});
    when(
      () => remote.page(
        page: any(named: 'page'),
        pageSize: any(named: 'pageSize'),
        tab: any(named: 'tab'),
        sort: any(named: 'sort'),
      ),
    ).thenAnswer(
      (_) async => const Paged(items: [], total: 0, page: 1, hasMore: false),
    );
    when(() => remote.payments(page: any(named: 'page'))).thenAnswer(
      (_) async => const Paged(items: [], total: 0, page: 1, hasMore: false),
    );
    repo.get('q1');
    await _settle();
    final q = repo.get('q1')!.quote!;
    expect(q.amount, 290);
    expect(q.expired, isFalse);
    expect(q.sentAt, DateTime.utc(2026, 11, 11, 9).millisecondsSinceEpoch);
    final d = q.detail!;
    expect(d.issue, 'Blocked drain line');
    expect(d.work, hasLength(2));
    expect(d.materials.single.qty, 2);
    expect(d.materials.single.price, 42.5);
    expect(d.materials.single.amount, 85);
    expect(d.labour, 180);
    expect(d.durationValue, 3);
    expect(d.durationUnit, 'hours');
    // 85 + 180 = 265: the rest is VAT.
    expect(d.vat, 25);
    final b = repo.get('q1')!;
    expect(b.canAcceptQuote, isTrue);
    expect(b.siteVisit?.findings, 'The drain tray is cracked.');
    expect(b.siteVisit?.photos.single.id, 'p1');

    final expiredQuote = finalQuoteFromJson(
      {
        ...(detail(expired: true)['quotes'] as Map)['final']
            as Map<String, dynamic>,
      },
      b,
      now: now,
    );
    expect(expiredQuote.expired, isTrue);

    // The live quotation (CLN-40008): 195 + 145 = 340, VAT 17 = 357.
    final live = finalQuoteFromJson(
      {
        'amount': 357,
        'materials': [
          {'name': 'R410A gas (1 kg)', 'qty': 1, 'price': 120, 'amount': 120},
          {'name': 'Drain cleaner', 'qty': 1, 'price': 25, 'amount': 25},
        ],
        // The materials' total as a number, not more parts (C106).
        'parts': 145,
        'labour': 195,
        'duration': {'value': 2, 'unit': 'hours'},
        'validUntil': '2026-11-17T14:52:17.529Z',
        'status': 'sent',
        'basis': 'site_visit',
      },
      b,
      now: now,
    );
    expect(live.amount, 357);
    expect(live.detail!.vat, 17);
    expect(
      live.lines.map((l) => l.amount).fold<double>(0, (a, b) => a + b),
      340,
    );
  });

  test(
    'a detail that fails offline is an error to retry, not not-found',
    () async {
      var calls = 0;
      when(() => remote.detail('z1')).thenAnswer((_) async {
        calls++;
        if (calls == 1) throw const NoInternetException();
        return {
          'booking': {'id': 'z1', 'ref': 'CLN-9', 'status': 'received'},
        };
      });
      when(() => remote.policy(any())).thenAnswer((_) async => {});
      when(
        () => remote.page(
          page: any(named: 'page'),
          pageSize: any(named: 'pageSize'),
          tab: any(named: 'tab'),
          sort: any(named: 'sort'),
        ),
      ).thenAnswer(
        (_) async => const Paged(items: [], total: 0, page: 1, hasMore: false),
      );
      when(() => remote.payments(page: any(named: 'page'))).thenAnswer(
        (_) async => const Paged(items: [], total: 0, page: 1, hasMore: false),
      );
      expect(repo.get('z1'), isNull);
      await _settle();
      expect(repo.detailError('z1'), isA<NoInternetException>());
      // No read on every rebuild after a failure: only Retry reads again.
      repo.get('z1');
      await _settle();
      expect(calls, 1);
      await repo.reload('z1');
      expect(calls, 2);
      expect(repo.detailError('z1'), isNull);
      expect(repo.get('z1')?.ref, 'CLN-9');
    },
  );

  test('pull to refresh reads the detail again at once', () async {
    var calls = 0;
    when(() => remote.detail('r1')).thenAnswer((_) async {
      calls++;
      return {
        'booking': {
          'id': 'r1',
          'ref': 'CLN-1',
          'status': calls == 1 ? 'confirmed' : 'assigned',
        },
      };
    });
    when(() => remote.policy(any())).thenAnswer((_) async => {});
    when(
      () => remote.page(
        page: any(named: 'page'),
        pageSize: any(named: 'pageSize'),
        tab: any(named: 'tab'),
        sort: any(named: 'sort'),
      ),
    ).thenAnswer(
      (_) async => const Paged(items: [], total: 0, page: 1, hasMore: false),
    );
    when(() => remote.payments(page: any(named: 'page'))).thenAnswer(
      (_) async => const Paged(items: [], total: 0, page: 1, hasMore: false),
    );
    repo.get('r1');
    await _settle();
    expect(repo.get('r1')?.status, 'confirmed');
    await repo.reload('r1');
    expect(calls, 2);
    expect(repo.get('r1')?.status, 'assigned');
  });

  test('with a saved address the notes stay within 1000; counts are whole', () {
    useLiveServerKit();
    addTearDown(BK.useSampleRules);
    final p = form()
      ..['extras'] = {'instructions': 'a' * 900, 'materials': 'cleany'}
      ..['location'] = {'area': 'the_pearl', 'access': 'b' * 300}
      ..['property'] = {
        'facility_type': 'compound',
        'floors': '4.6',
        'units': '12',
        'facility_units': '80.2',
      };
    expect(visitNotesTooLong(p, savedAddress: true), isTrue);
    // The saved address's own notes aren't repeated (the server has them).
    expect(
      visitNotesTooLong(p, savedAddress: true, savedNotes: 'b' * 300),
      isFalse,
    );
    expect(visitNotesTooLong(p, savedAddress: false), isFalse);
    final body = repo.submitBody(
      p,
      const SubmitOptions(addressId: 'a1', idem: 'k'),
    );
    expect((body['instructions'] as String).length, 1000);
    expect(body['floors'], isA<int>());
    expect(body['floors'], 5);
    expect(body['units'], 12);
    expect(body['facilityUnits'], 80);
  });

  test('the new fields: checklist states, can.receipt, team id, nameAr, '
      'basis, cancellation free and refund', () async {
    when(() => remote.detail('n1')).thenAnswer(
      (_) async => {
        'booking': {
          'id': 'n1',
          'ref': 'CLN-5',
          'status': 'completed',
          'pricing': 'quote',
          'categoryKey': 'plumbing',
        },
        'lines': [
          {
            'id': 'l1',
            'typeKey': 'pl_block',
            'nameEn': 'Blocked drains',
            'nameAr': 'انسداد المجاري',
            'hours': 3,
            'done': false,
            'state': 'skipped',
            'skipReason': 'No access to the roof.',
          },
          {'id': 'l2', 'typeKey': 'pl_leak', 'done': true},
        ],
        'team': [
          {'id': 't9', 'name': 'Rahul Nair', 'jobTitle': 'Technician'},
        ],
        'quotes': {
          'final': {
            'amount': 85,
            'materials': [
              {
                'name': 'Drain tray',
                'nameAr': 'صينية التصريف',
                'qty': 1,
                'price': 85,
                'amount': 85,
              },
            ],
            'status': 'declined',
            'declineReason': 'Too dear',
            'declineReasonKey': 'price',
            'basis': 'review',
          },
        },
        'cancellation': {
          'reason': 'plans',
          'fee': 20,
          'free': false,
          'refund': 0,
          'status': 'pending',
        },
        'can': {'review': false, 'receipt': true},
      },
    );
    when(() => remote.policy(any())).thenAnswer((_) async => {});
    when(
      () => remote.page(
        page: any(named: 'page'),
        pageSize: any(named: 'pageSize'),
        tab: any(named: 'tab'),
        sort: any(named: 'sort'),
      ),
    ).thenAnswer(
      (_) async => const Paged(items: [], total: 0, page: 1, hasMore: false),
    );
    when(() => remote.payments(page: any(named: 'page'))).thenAnswer(
      (_) async => const Paged(items: [], total: 0, page: 1, hasMore: false),
    );
    repo.get('n1');
    await _settle();
    final b = repo.get('n1')!;
    expect(b.checklist.map((c) => c.state), ['skipped', 'done']);
    expect(b.checklist.first.reason, 'No access to the roof.');
    expect(b.checklist.first.label.ar, 'انسداد المجاري');
    expect(b.canReceipt, isTrue);
    expect(repo.teamOf(b).single.id, 't9');
    expect(b.quote?.detail?.materials.single.nameAr, 'صينية التصريف');
    expect(b.quote?.note, 'review');
    expect(b.quote?.reasonKey, 'price');
    expect(b.cancelRequest?.free, isFalse);
    expect(b.cancelRequest?.fee, 20);
  });

  test('several services in one visit, then a second booking', () async {
    var n = 0;
    final keys = <Object?>[];
    when(() => remote.create(any())).thenAnswer((inv) async {
      final body = inv.positionalArguments.first as Map<String, dynamic>;
      keys.add(body['idempotencyKey']);
      n++;
      return {'id': 'new$n', 'ref': 'CLN-5000$n', 'status': 'received'};
    });
    when(() => remote.detail(any())).thenThrow(const NoInternetException());
    final p = form()
      ..['service'] = {
        'category': 'residential_cleaning',
        'types': ['res_regular', 'res_deep'],
      }
      ..['schedule'] = {
        'booking_type': 'scheduled',
        'date': '2026-11-15',
        'window': 'morning',
        'hours': {'res_regular': 2, 'res_deep': 3},
      };
    final body = repo.submitBody(p, const SubmitOptions(idem: 'k1'));
    expect(body['types'], ['res_regular', 'res_deep']);
    expect(body['hours'], {'res_regular': 2, 'res_deep': 3});

    final first = await repo.submit(p, const SubmitOptions(idem: 'k1'));
    final second = await repo.submit(form(), const SubmitOptions(idem: 'k2'));
    expect(first.dataOrNull, 'new1');
    expect(second.dataOrNull, 'new2');
    expect(keys, ['k1', 'k2']);
    expect(repo.peek('new1')?.types, ['res_regular', 'res_deep']);
    expect(repo.peek('new2'), isNotNull);
  });

  test('a failed tab page is an error, not an empty tab', () async {
    when(
      () => remote.page(
        page: any(named: 'page'),
        pageSize: any(named: 'pageSize'),
        tab: any(named: 'tab'),
        sort: any(named: 'sort'),
      ),
    ).thenThrow(const NoInternetException());
    final r = await repo.tabPage('active', page: 2);
    expect(r.isError, isTrue);
  });
}
