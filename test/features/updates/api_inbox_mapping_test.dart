import 'package:cleany/features/updates/data/datasources/inbox_remote_data_source.dart';
import 'package:cleany/features/updates/domain/entities/inbox_entities.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // The spec's `InboxItem` example (signed-in only: not checked live).
  test('an InboxItem keeps the server\'s wording', () {
    final n = notificationFromJson({
      'id': '0f3c2a1b-7e6d-4c5b-8a9f-1e2d3c4b5a60',
      'kind': 'admin_message',
      'title': 'Welcome!',
      'body': "Thanks for joining. Here's what's new this week.",
      'data': {'screen': 'notifications'},
      'read': false,
      'createdAt': '2026-09-24T12:00:00.000Z',
    });
    expect(n.title, 'Welcome!');
    expect(n.read, isFalse);
    expect(n.data, {'screen': 'notifications'});
    expect(n.category, 'offers');
    expect(n.markRead().title, 'Welcome!');
  });

  test('the server\'s unread count drives the badge', () {
    final s = InboxState(
      items: const [],
      feed: const [],
      feedSeenAt: DateTime(2026),
      hasFeed: false,
      unreadTotal: 7,
    );
    expect(s.unread, 7);
    expect(s.copyWith(unreadTotal: () => 0).unread, 0);
  });

  // QA D3/D4: a Shop notification sat under Offers and opened nothing.
  test('a Shop notification: under Shop, opens its order', () {
    final n = notificationFromJson({
      'id': 'n1',
      'kind': 'shop_delivered',
      'group': 'shop',
      'title': 'Delivered',
      'body': 'CS-2026-0142 was delivered.',
      'data': {
        'screen': 'shop_order',
        'shopOrderId': 'o142',
        'ref': 'CS-2026-0142',
      },
      'read': false,
      'createdAt': '2026-11-15T09:00:00.000Z',
    });
    expect(n.category, 'shop');
    expect(n.orderId, 'o142');
    expect(n.markRead().category, 'shop');
    expect(n.markRead().orderId, 'o142');
  });

  test('without a group: the kind, then the data', () {
    AppNotification of(String kind, Map<String, String> data) =>
        notificationFromJson({
          'id': 'n',
          'kind': kind,
          'title': 't',
          'data': data,
          'createdAt': '2026-11-15T09:00:00.000Z',
        });
    expect(of('shop_out', const {}).category, 'shop');
    expect(of('admin_message', const {}).category, 'offers');
    expect(of('support_request', const {}).category, 'support');
    expect(of('team_assigned', const {'bookingId': 'b1'}).category, 'bookings');
    expect(of('admin_message', const {'shopOrderId': 'o1'}).orderId, 'o1');
  });

  test('the group wins over the kind', () {
    final n = notificationFromJson({
      'id': 'n',
      'kind': 'admin_message',
      'group': 'support',
      'title': 't',
      'createdAt': '2026-11-15T09:00:00.000Z',
    });
    expect(n.category, 'support');
  });
}
