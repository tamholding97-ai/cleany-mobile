import 'package:cleany/core/network/network_exception.dart';
import 'package:cleany/features/support/data/datasources/support_requests_remote_data_source.dart';
import 'package:cleany/features/support/data/repositories/api_support_repository.dart';
import 'package:cleany/features/support/data/datasources/help_remote_data_source.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/live_api.dart';

import 'package:mocktail/mocktail.dart';

class _Remote extends Mock implements SupportRequestsRemoteDataSource {}

// The spec's examples (signed in only: checked against the schema).
void main() {
  test('a row of GET /support-requests', () {
    final t = ticketFromJson({
      'id': 'r1',
      'ref': 'SR-1001',
      'type': 'damage',
      'status': 'in_review',
      'booking': null,
      'hasReply': true,
      'createdAt': '2026-11-12T08:00:00.000Z',
    });
    expect(t.ref, 'SR-1001');
    expect(t.type, 'damage');
    expect(t.status, 'in_review');
    expect(t.isOpen, isTrue);
    expect(t.hasReply, isTrue);
    expect(t.history.map((h) => h.status), ['open', 'in_review']);
  });

  test('a request with its conversation and status changes', () {
    final t = ticketFromJson({
      'id': 'r1',
      'ref': 'SR-1001',
      'type': 'booking',
      'status': 'resolved',
      'description': 'The team arrived late.',
      'booking': {'id': 'b1', 'ref': 'CLN-40012'},
      'createdAt': '2026-11-12T08:00:00.000Z',
      'messages': [
        {
          'kind': 'message',
          'from': 'cleany',
          'body': 'We have asked the team.',
          'createdAt': '2026-11-12T09:00:00.000Z',
        },
        {
          'kind': 'status',
          'status': 'resolved',
          'createdAt': '2026-11-12T10:00:00.000Z',
        },
        {
          'kind': 'message',
          'from': 'customer',
          'body': 'Thank you',
          'createdAt': '2026-11-12T10:05:00.000Z',
        },
      ],
    });
    // The API's own key, as it is.
    expect(t.type, 'booking');
    expect(t.bookingId, 'b1');
    expect(t.description, 'The team arrived late.');
    expect(t.messages.map((m) => m.fromCleany), [true, false]);
    expect(t.stepOf('resolved')?.at, DateTime.utc(2026, 11, 12, 10));
    expect(t.isOpen, isFalse);
  });

  test('request types are the API\'s own keys, sent and read as they are', () {
    final help = helpFromJson(liveOf('support'));
    expect(help.requestTypes.map((t) => t.key), contains('late'));
    expect(help.requestTypes.first.name.en, 'A booking');
    expect(help.requestTypes.first.aboutBooking, isTrue);
    expect(help.limits.descriptionMin, 5);
    expect(help.limits.descriptionMax, 2000);
    expect(help.limits.replyMax, 2000);
    expect(help.limits.photos, 4);
    expect(help.contact?.email, 'support@cleany.qa');
    // Not offered on the server today: hidden in the app.
    expect(help.contact?.phone, isNull);
    expect(help.contact?.whatsapp, isNull);
  });

  test('sending: the fields, the phone in +974 form', () async {
    final remote = _Remote();
    when(
      () => remote.create(
        type: any(named: 'type'),
        description: any(named: 'description'),
        bookingId: any(named: 'bookingId'),
        contactPhone: any(named: 'contactPhone'),
        photos: any(named: 'photos'),
      ),
    ).thenAnswer(
      (_) async => {
        'id': 'r9',
        'ref': 'SR-1009',
        'status': 'open',
        'photos': const [],
        'messages': const [],
      },
    );
    final r = await ApiSupportRepository(remote).create(
      bookingId: 'b1',
      type: 'late',
      description: '  The team arrived an hour late.  ',
      contactPhone: '5512 3456',
    );
    expect(r.dataOrNull?.ref, 'SR-1009');
    expect(r.dataOrNull?.status, 'open');
    verify(
      () => remote.create(
        // The API's own key (`requestTypes`), as it is.
        type: 'late',
        description: 'The team arrived an hour late.',
        bookingId: 'b1',
        contactPhone: '+97455123456',
        photos: const [],
      ),
    ).called(1);
  });

  test('not this customer\'s: not_found', () async {
    final remote = _Remote();
    when(() => remote.detail('x')).thenThrow(
      const BadRequestException('Not found', errorCode: 'REQUEST_NOT_FOUND'),
    );
    final r = await ApiSupportRepository(remote).detail('x');
    expect(
      r.when(success: (_) => null, error: (e) => e.errorCode),
      'not_found',
    );
  });

  test('a message from "you" is the customer\'s (QA r5)', () {
    final t = ticketFromJson({
      'id': 'r1',
      'ref': 'SR-1',
      'type': 'booking',
      'status': 'open',
      'description': 'x',
      'createdAt': '2026-11-15T10:00:00.000Z',
      'messages': [
        {
          'kind': 'message',
          'from': 'you',
          'body': 'Any news?',
          'createdAt': '2026-11-15T11:00:00.000Z',
        },
        {
          'kind': 'message',
          'from': 'cleany',
          'body': 'On it.',
          'createdAt': '2026-11-15T12:00:00.000Z',
        },
      ],
    });
    expect(t.messages.map((m) => m.fromCleany), [false, true]);
  });
}
