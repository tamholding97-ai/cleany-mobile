import '../../../../core/network/api_result.dart';
import '../../../../core/network/paged.dart';
import '../../../../core/sample/sample_support.dart';
import '../../../profile/data/sample/sample_account_seed.dart';
import '../../domain/entities/inbox_entities.dart';
import '../../domain/repositories/inbox_repository.dart';
import '../sample/sample_feed_data.dart';

/// Mirrors the prototype's `inbox` and `feed`, with `seed.js`'s
/// notifications.
class SampleInboxRepository implements InboxRepository {
  SampleInboxRepository(
    this._seed, {
    Future<void> Function()? delay,
    Future<bool> Function()? isSampleCustomer,
  }) : _isSampleCustomer = isSampleCustomer ?? (() async => true),
       _delay = delay ?? sampleDelay,
       _feedSeenAt = _seed.now.subtract(const Duration(days: 1)) {
    final s = _seed;
    final h20 = s.now.subtract(const Duration(hours: 20));
    _items.addAll([
      _n(
        kind: 'ticket_resolved',
        ticketId: 't_seed0',
        ref: 'SR-1036',
        at: s.b0End.add(const Duration(hours: 22)),
      ),
      _n(
        kind: 'job_completed',
        bookingId: 'b_seed2',
        ref: 'CLN-40204',
        at: s.b2CompletedAt,
      ),
      _n(
        kind: 'booking_confirmed',
        bookingId: 'b_seed4',
        ref: 'CLN-40226',
        at: s.upConfirmedAt,
      ),
      _n(
        kind: 'booking_assigned',
        bookingId: 'b_seed4',
        ref: 'CLN-40226',
        at: s.upAssignedAt,
      ),
      _n(
        kind: 'booking_assigned',
        bookingId: 'b_seed7',
        ref: 'CLN-40229',
        at: s.upLumenAssignedAt,
      ),
      _n(kind: 'promo_morning', at: h20, read: false),
      _n(
        kind: 'quote_ready',
        bookingId: 'b_seed8',
        ref: 'CLN-40230',
        amount: 180,
        at: h20,
        read: false,
      ),
    ]);
  }

  final SampleAccountSeed _seed;
  final Future<void> Function() _delay;

  /// The seeded notifications are Noor's; another member starts with none.
  final Future<bool> Function() _isSampleCustomer;
  final _items = <AppNotification>[];
  DateTime _feedSeenAt;
  int _seq = 100;

  AppNotification _n({
    required String kind,
    required DateTime at,
    bool read = true,
    String? bookingId,
    String? ticketId,
    String? ref,
    num? amount,
  }) => AppNotification(
    id: 'n${_seq++}',
    kind: kind,
    at: at,
    read: read,
    bookingId: bookingId,
    ticketId: ticketId,
    ref: ref,
    amount: amount,
  );

  List<AppNotification> get _sorted =>
      [..._items]..sort((a, b) => b.at.compareTo(a.at));

  @override
  Future<ApiResult<InboxState>> load({required bool signedIn}) async {
    await _delay();
    final own = signedIn && await _isSampleCustomer();
    final feed = [
      for (final f in feedData)
        (
          item: f,
          at: _seed.now.subtract(
            Duration(minutes: (f.days * Duration.minutesPerDay).round()),
          ),
        ),
    ]..sort((a, b) => b.at.compareTo(a.at));
    return ApiResult.success(
      InboxState(
        items: own ? _sorted : const [],
        feed: feed,
        feedSeenAt: _feedSeenAt,
      ),
    );
  }

  /// [load] answers everything: no further pages.
  @override
  Future<ApiResult<Paged<AppNotification>>> notifications(int page) async =>
      ApiResult.success(
        Paged(items: const [], total: 0, page: page, hasMore: false),
      );

  @override
  Future<ApiResult<Paged<({FeedItem item, DateTime at})>>> feed(
    int page,
  ) async => ApiResult.success(
    Paged(items: const [], total: 0, page: page, hasMore: false),
  );

  @override
  AppNotification add(AppNotification draft) {
    final n = AppNotification(
      id: 'n${_seq++}',
      kind: draft.kind,
      at: draft.at,
      bookingId: draft.bookingId,
      ticketId: draft.ticketId,
      orderId: draft.orderId,
      ref: draft.ref,
      amount: draft.amount,
      fee: draft.fee,
      diff: draft.diff,
      later: draft.later,
      staffId: draft.staffId,
      order: draft.order,
    );
    _items.add(n);
    return n;
  }

  @override
  Future<void> read(String id) async {
    final i = _items.indexWhere((n) => n.id == id);
    if (i >= 0) _items[i] = _items[i].markRead();
  }

  @override
  Future<void> readAll() async {
    for (var i = 0; i < _items.length; i++) {
      _items[i] = _items[i].markRead();
    }
  }

  @override
  Future<void> markFeedSeen(DateTime at) async => _feedSeenAt = at;
}
