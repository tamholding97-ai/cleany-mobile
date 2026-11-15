import '../../../../core/riverpod/paginated_state.dart';
import '../../../../core/utils/i18n.dart';
import '../../../shop/domain/entities/shop_entities.dart';

/// One stored notification event; worded when shown, so switching language
/// re-words the whole inbox.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.at,
    this.read = false,
    this.bookingId,
    this.ticketId,
    this.orderId,
    this.ref,
    this.amount,
    this.fee,
    this.diff,
    this.later = false,
    this.staffId,
    this.order,
    this.title,
    this.body,
    this.data = const {},
    this.group,
  });

  /// The bell's filters, as the API names them (`InboxItem.group`).
  static const groups = {'bookings', 'offers', 'support', 'shop'};

  final String id, kind;

  /// The API's filter for it (`group`): `bookings`, `offers`, `support`
  /// or `shop`; null for the sample's events.
  final String? group;

  /// Worded by the server (`GET /notifications`), in the app's language;
  /// null for the sample's events, worded when shown.
  final String? title, body;

  /// For the app, e.g. `{screen: notifications}` (`InboxItem.data`).
  final Map<String, String> data;
  final DateTime at;
  final bool read, later;
  final String? bookingId, ticketId, orderId, ref, staffId;
  final num? amount, fee, diff;

  /// The shop order, for its delivery window.
  final ShopOrder? order;

  /// `notifCategory`.
  String get category {
    if (group case final g? when groups.contains(g)) return g;
    if (title != null) {
      // Without a group: the spec's kinds (`shop_*`: shop).
      if (orderId != null || kind.startsWith('shop_')) return 'shop';
      // The API's kinds: `admin_message` (from the dashboard) or one the
      // project adds.
      if (bookingId != null || kind.startsWith('booking')) return 'bookings';
      if (kind.startsWith('ticket') || kind.startsWith('support')) {
        return 'support';
      }
      return 'offers';
    }
    if (kind.startsWith('shop_')) return 'shop';
    if (kind.startsWith('promo') || kind == 'welcome') return 'offers';
    if (kind.startsWith('quote') && bookingId != null) return 'bookings';
    if (kind.startsWith('ticket') ||
        kind.startsWith('quote') ||
        kind == 'deletion_requested') {
      return 'support';
    }
    return 'bookings';
  }

  AppNotification markRead() => AppNotification(
    id: id,
    kind: kind,
    at: at,
    read: true,
    bookingId: bookingId,
    ticketId: ticketId,
    orderId: orderId,
    ref: ref,
    amount: amount,
    fee: fee,
    diff: diff,
    later: later,
    staffId: staffId,
    order: order,
    title: title,
    body: body,
    data: data,
    group: group,
  );
}

/// One card of offers, news and tips (`FEED`).
class FeedItem {
  const FeedItem({
    required this.id,
    required this.kind,
    required this.days,
    this.providerId,
    this.img,
    this.pos,
    required this.title,
    required this.body,
    required this.ctaKind,
    this.ctaId,
    this.isNew,
  });

  /// `company`, `category`, `book`, `url` (a web page in [ctaId]) or
  /// `none` (no button).
  final String id, kind, ctaKind;

  /// The server's own "new" (`GET /updates`); null: newer than the last
  /// visit.
  final bool? isNew;
  final double days;
  final String? providerId, img, pos, ctaId;
  final Bilingual title, body;
}

/// The bell: notifications, the feed, and when the feed was last looked at.
class InboxState {
  const InboxState({
    required this.items,
    required this.feed,
    required this.feedSeenAt,
    this.hasFeed = true,
    this.unreadTotal,
    this.unseenFeed,
    this.itemsPage = PageCursor.done,
    this.feedPage = PageCursor.done,
  });

  /// How far [items] (`GET /notifications`) and [feed] (`GET /updates`)
  /// are read: the inbox loads the next page as its end comes into view.
  final PageCursor itemsPage;
  final PageCursor feedPage;

  /// The server's count of offers and news not seen yet (`unseen`).
  final int? unseenFeed;

  final List<AppNotification> items;

  /// False against the API: it has no offers, news and tips yet, so the
  /// bell shows the notifications only.
  final bool hasFeed;

  /// The server's `unreadCount` (across every page), when it says.
  final int? unreadTotal;

  /// Each item with when it went out, newest first.
  final List<({FeedItem item, DateTime at})> feed;
  final DateTime feedSeenAt;

  int get unread => unreadTotal ?? items.where((n) => !n.read).length;

  /// `feed.unseen`.
  int get fresh =>
      unseenFeed ?? feed.where((f) => f.at.isAfter(feedSeenAt)).length;

  /// [unreadTotal] is recounted from [items] when they change locally
  /// (one read, all read), as the server would.
  InboxState copyWith({
    List<AppNotification>? items,
    DateTime? feedSeenAt,
    int? Function()? unreadTotal,
    List<({FeedItem item, DateTime at})>? feed,
    PageCursor? itemsPage,
    PageCursor? feedPage,
  }) => InboxState(
    items: items ?? this.items,
    feed: feed ?? this.feed,
    itemsPage: itemsPage ?? this.itemsPage,
    feedPage: feedPage ?? this.feedPage,
    feedSeenAt: feedSeenAt ?? this.feedSeenAt,
    hasFeed: hasFeed,
    unreadTotal: unreadTotal != null ? unreadTotal() : this.unreadTotal,
    // Looking at the feed sees it all.
    unseenFeed: feedSeenAt != null && unseenFeed != null ? 0 : unseenFeed,
  );
}
