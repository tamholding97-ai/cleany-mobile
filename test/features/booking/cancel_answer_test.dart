import 'dart:convert';
import 'dart:io';

import 'package:cleany/core/network/paged.dart';
import 'package:cleany/features/booking/data/datasources/booking_remote_data_source.dart';
import 'package:cleany/features/booking/data/repositories/api_booking_repository.dart';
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

Future<void> _settle() async {
  for (var i = 0; i < 4; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

// Live CLN-40036 (15 Nov): `GET /bookings/{id}` `cancellation`.
const _accepted = {
  'id': '940dd40e',
  'reason': 'plans',
  'note': null,
  'fee': 0,
  'feePct': 0,
  'free': true,
  'refund': 0,
  'status': 'accepted',
  'createdAt': '2026-11-15T14:48:07.677Z',
  'decidedAt': '2026-11-15T14:48:16.186Z',
  'companyNote': 'Cancelled as asked.',
};

Map<String, dynamic> _detail(String status, Map<String, dynamic>? c) => {
  'booking': {
    'id': 'b36',
    'ref': 'CLN-40036',
    'status': status,
    'startAt': '2026-11-21T09:00:00.000Z',
    'endAt': '2026-11-21T11:00:00.000Z',
  },
  'cancellation': ?c,
};

Map<String, dynamic> _policy({required bool reschedule}) => {
  'reschedule': {
    'allowed': reschedule,
    'reason': reschedule ? null : 'cancel_pending',
    'until': '2026-11-20T09:00:00.000Z',
  },
  'cancel': {'allowed': false, 'reason': 'pending'},
};

void main() {
  late _Remote remote;
  late ApiBookingRepository repo;
  var language = 'en';
  final now = DateTime.utc(2026, 11, 15, 15).millisecondsSinceEpoch;

  setUp(() {
    language = 'en';
    remote = _Remote();
    repo = ApiBookingRepository(
      remote: remote,
      catalog: _catalog(),
      customerId: () => 'u1',
      now: () => now,
      language: () => language,
    );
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
  });

  tearDown(() => repo.dispose());

  test('QA A3: the company\'s note and the time it answered', () {
    final r = cancelRequestFromJson(_accepted)!;
    expect(r.status, 'accepted');
    expect(r.answer, 'Cancelled as asked.');
    expect(
      r.decidedAt,
      DateTime.utc(2026, 11, 15, 14, 48, 16, 186).millisecondsSinceEpoch,
    );
  });

  test('QA A3: a row\'s bare `cancelRequest {status}` keeps the detail\'s '
      'times and note', () async {
    when(() => remote.detail('b36'))
        .thenAnswer((_) async => _detail('cancelled', _accepted));
    when(() => remote.policy(any()))
        .thenAnswer((_) async => _policy(reschedule: false));
    repo.get('b36');
    await _settle();
    when(
      () => remote.page(
        page: any(named: 'page'),
        pageSize: any(named: 'pageSize'),
        tab: any(named: 'tab'),
        sort: any(named: 'sort'),
      ),
    ).thenAnswer(
      (_) async => const Paged(
        items: [
          {
            'id': 'b36',
            'ref': 'CLN-40036',
            'status': 'cancelled',
            'cancelRequest': {'status': 'accepted'},
          },
        ],
        total: 1,
        page: 1,
        hasMore: false,
      ),
    );
    await repo.refresh();
    final r = repo.get('b36')!.cancelRequest!;
    expect(r.decidedAt, isNotNull);
    expect(r.at, isNot(0));
    expect(r.answer, 'Cancelled as asked.');
  });

  test('QA A1: a declined cancellation reads the policy again', () async {
    var declined = false;
    when(() => remote.detail('b36')).thenAnswer(
      (_) async => _detail('assigned', {
        ..._accepted,
        'status': declined ? 'declined' : 'pending',
        'decidedAt': declined ? '2026-11-15T14:50:00.000Z' : null,
      }),
    );
    when(() => remote.policy('b36'))
        .thenAnswer((_) async => _policy(reschedule: declined));
    final b = repo.get('b36');
    await _settle();
    repo.get('b36');
    await _settle();
    expect(repo.rescheduleRule(repo.get('b36')!).allowed, isFalse);
    expect(b?.id ?? 'b36', 'b36');

    declined = true;
    await repo.reload('b36');
    repo.get('b36');
    await _settle();
    expect(repo.get('b36')!.cancelRequest!.status, 'declined');
    expect(repo.rescheduleRule(repo.get('b36')!).allowed, isTrue);
  });

  test('QA A1: the detail moving on (not by pull) drops the policy', () async {
    var declined = false;
    when(() => remote.detail('b36')).thenAnswer(
      (_) async => _detail('assigned', {
        ..._accepted,
        'status': declined ? 'declined' : 'pending',
      }),
    );
    when(() => remote.policy('b36'))
        .thenAnswer((_) async => _policy(reschedule: declined));
    repo.get('b36');
    await _settle();
    repo.get('b36');
    await _settle();
    expect(repo.rescheduleRule(repo.get('b36')!).allowed, isFalse);
    declined = true;
    // The 20 s re-read while the page is open.
    await repo.loadDetailForTest('b36');
    repo.get('b36');
    await _settle();
    expect(repo.rescheduleRule(repo.get('b36')!).allowed, isTrue);
  });

  test('QA A6: the policy is read again in the new language', () async {
    when(() => remote.detail('b36'))
        .thenAnswer((_) async => _detail('assigned', null));
    when(() => remote.policy('b36'))
        .thenAnswer((_) async => _policy(reschedule: true));
    repo.get('b36');
    await _settle();
    repo.get('b36');
    await _settle();
    verify(() => remote.policy('b36')).called(1);
    language = 'ar';
    repo.get('b36');
    await _settle();
    verify(() => remote.policy('b36')).called(1);
  });
}
