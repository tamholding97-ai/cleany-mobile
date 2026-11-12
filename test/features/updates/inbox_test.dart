import 'package:cleany/features/profile/data/sample/sample_account_seed.dart';
import 'package:cleany/features/updates/data/repositories/sample_inbox_repository.dart';
import 'package:cleany/features/updates/domain/entities/inbox_entities.dart';
import 'package:flutter_test/flutter_test.dart';

AppNotification _n(String kind, {String? bookingId}) => AppNotification(
  id: 'x',
  kind: kind,
  at: DateTime.utc(2026),
  bookingId: bookingId,
);

void main() {
  final now = DateTime.utc(2026, 11, 9, 9);
  SampleInboxRepository make() =>
      SampleInboxRepository(SampleAccountSeed(now), delay: () async {});

  test('notifications fall into the prototype\'s categories', () {
    expect(_n('shop_placed').category, 'shop');
    expect(_n('promo_morning').category, 'offers');
    expect(_n('welcome').category, 'offers');
    expect(_n('quote_ready', bookingId: 'b').category, 'bookings');
    expect(_n('quote_received').category, 'support');
    expect(_n('ticket_resolved').category, 'support');
    expect(_n('deletion_requested').category, 'support');
    expect(_n('booking_confirmed').category, 'bookings');
  });

  test('the seed has two unread and one new item in the feed', () async {
    final s = (await make().load(signedIn: true)).dataOrNull!;
    expect(s.items, hasLength(7));
    expect(s.unread, 2);
    expect(s.fresh, 1);
    expect(s.feed, hasLength(8));
    expect(s.items.first.at.isBefore(s.items.last.at), isFalse);
  });

  test('another member starts with no notifications', () async {
    final repo = SampleInboxRepository(
      SampleAccountSeed(now),
      delay: () async {},
      isSampleCustomer: () async => false,
    );
    expect((await repo.load(signedIn: true)).dataOrNull!.items, isEmpty);
  });

  test('a guest has the feed but no notifications', () async {
    final s = (await make().load(signedIn: false)).dataOrNull!;
    expect(s.items, isEmpty);
    expect(s.feed, isNotEmpty);
  });

  test('reading all clears unread; seeing the feed clears new', () async {
    final repo = make();
    await repo.readAll();
    await repo.markFeedSeen(now);
    final s = (await repo.load(signedIn: true)).dataOrNull!;
    expect(s.unread, 0);
    expect(s.fresh, 0);
  });

  test('a new notification is unread and on top', () async {
    final repo = make();
    repo.add(AppNotification(id: '', kind: 'ticket_created', at: now));
    final s = (await repo.load(signedIn: true)).dataOrNull!;
    expect(s.items.first.kind, 'ticket_created');
    expect(s.unread, 3);
  });
}
