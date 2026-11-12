import 'dart:convert';
import 'dart:io';

import 'package:cleany/features/updates/data/datasources/inbox_remote_data_source.dart';
import 'package:cleany/features/updates/data/repositories/api_inbox_repository.dart';
import 'package:cleany/features/updates/domain/entities/inbox_entities.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Remote extends Mock implements InboxRemoteDataSource {}

/// Real replies from app-api.cleany.qa (12 Nov 2026).
final Map<String, dynamic> _live = jsonDecode(
  File('test/fixtures/api/app_live_2026-11-12.json').readAsStringSync(),
) as Map<String, dynamic>;

Map<String, dynamic> _updates() =>
    (_live['updates'] as Map<String, dynamic>)['data'] as Map<String, dynamic>;

void main() {
  test('GET /updates maps onto the feed\'s cards', () {
    final feed = feedFromJson(_updates());
    expect(feed.map((f) => f.item.kind), ['offer', 'news', 'tip']);
    final offer = feed.first.item;
    expect(offer.title.en, '15% off deep cleaning');
    expect(offer.ctaKind, 'category');
    expect(offer.ctaId, 'deep_cleaning');
    expect(offer.isNew, isFalse);
    expect(feed.first.at, DateTime.utc(2026, 11, 11, 14, 13, 52, 451));
    // No link: no button.
    expect(feed[1].item.ctaKind, 'none');
  });

  test(
    'a guest sees the feed; a member\'s unseen count is the server\'s',
    () async {
      final remote = _Remote();
      when(() => remote.updates()).thenAnswer((_) async => _updates());
      final repo = ApiInboxRepository(remote);
      final guest = (await repo.load(signedIn: false)).dataOrNull!;
      expect(guest.hasFeed, isTrue);
      expect(guest.feed, hasLength(3));
      expect(guest.fresh, 0);

      when(() => remote.page()).thenAnswer(
        (_) async =>
            (items: <AppNotification>[], unreadCount: 0, hasMore: false),
      );
      when(() => remote.updates())
          .thenAnswer((_) async => {..._updates(), 'unseen': 2});
      final member = (await repo.load(signedIn: true)).dataOrNull!;
      expect(member.fresh, 2);
      // Opening the feed sees it all.
      expect(member.copyWith(feedSeenAt: DateTime(2026)).fresh, 0);

      when(() => remote.updatesSeen()).thenAnswer((_) async {});
      await repo.markFeedSeen(DateTime(2026));
      verify(() => remote.updatesSeen()).called(1);
    },
  );

  test('the feed failing leaves the notifications', () async {
    final remote = _Remote();
    when(() => remote.updates()).thenThrow(Exception('offline'));
    when(() => remote.page()).thenAnswer(
      (_) async => (items: <AppNotification>[], unreadCount: 3, hasMore: false),
    );
    final s = (await ApiInboxRepository(remote).load(signedIn: true))
        .dataOrNull!;
    expect(s.hasFeed, isFalse);
    expect(s.unread, 3);
  });
}
