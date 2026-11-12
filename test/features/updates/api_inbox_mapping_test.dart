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
}
