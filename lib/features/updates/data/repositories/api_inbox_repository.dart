import '../../../../core/network/api_result.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/network/paged.dart';
import '../../../../core/riverpod/paginated_state.dart';
import '../../domain/entities/inbox_entities.dart';
import '../../domain/repositories/inbox_repository.dart';
import '../datasources/inbox_remote_data_source.dart';

/// The member's inbox from the API (`GET /notifications`, 20 a page,
/// newest first), and offers, news and tips (`GET /updates`, for guests
/// too).
class ApiInboxRepository implements InboxRepository {
  ApiInboxRepository(this._remote);

  final InboxRemoteDataSource _remote;

  static final _epoch = DateTime.fromMillisecondsSinceEpoch(0);

  bool _signedIn = false;

  /// The feed failing leaves the bell with the notifications alone.
  Future<
    ({List<({FeedItem item, DateTime at})> items, int? unseen, bool hasMore})?
  >
  _feed() async {
    try {
      final j = await _remote.updates();
      final unseen = j['unseen'];
      return (
        items: feedFromJson(j),
        unseen: unseen is num ? unseen.toInt() : null,
        hasMore: pageHasMore(j),
      );
    } catch (_) {
      return null;
    }
  }

  static PageCursor _cursor(bool? hasMore) =>
      PageCursor(hasMore: hasMore ?? false);

  @override
  Future<ApiResult<Paged<AppNotification>>> notifications(int page) async {
    try {
      final p = await _remote.page(page: page);
      return ApiResult.success(
        Paged(items: p.items, total: 0, page: page, hasMore: p.hasMore),
      );
    } on AppException catch (e) {
      return ApiResult.error(e);
    }
  }

  @override
  Future<ApiResult<Paged<({FeedItem item, DateTime at})>>> feed(
    int page,
  ) async {
    try {
      final j = await _remote.updates(page: page);
      return ApiResult.success(
        Paged(
          items: feedFromJson(j),
          total: 0,
          page: page,
          hasMore: pageHasMore(j),
        ),
      );
    } on AppException catch (e) {
      return ApiResult.error(e);
    } catch (e) {
      return ApiResult.error(UnknownException(e.toString()));
    }
  }

  @override
  Future<ApiResult<InboxState>> load({required bool signedIn}) async {
    _signedIn = signedIn;
    if (!signedIn) {
      final feed = await _feed();
      return ApiResult.success(
        InboxState(
          items: const [],
          feed: feed?.items ?? const [],
          feedSeenAt: _epoch,
          hasFeed: feed != null && feed.items.isNotEmpty,
          // A guest has no "seen": nothing counts on the bell.
          unseenFeed: 0,
          feedPage: _cursor(feed?.hasMore),
        ),
      );
    }
    final feeding = _feed();
    try {
      final page = await _remote.page();
      final feed = await feeding;
      return ApiResult.success(
        InboxState(
          items: page.items,
          feed: feed?.items ?? const [],
          feedSeenAt: _epoch,
          hasFeed: feed != null && feed.items.isNotEmpty,
          unreadTotal: page.unreadCount,
          unseenFeed: feed?.unseen ?? 0,
          itemsPage: _cursor(page.hasMore),
          feedPage: _cursor(feed?.hasMore),
        ),
      );
    } on AppException catch (e) {
      return ApiResult.error(e);
    }
  }

  /// Events the app notices itself aren't kept: the server's inbox is the
  /// record (every push is saved there too).
  @override
  AppNotification? add(AppNotification draft) => null;

  /// Best effort: the list already shows it read.
  @override
  Future<void> read(String id) async {
    try {
      await _remote.read(id);
    } on AppException {
      // Read again on the next load.
    }
  }

  @override
  Future<void> readAll() async {
    try {
      await _remote.readAll();
    } on AppException {
      // As [read].
    }
  }

  @override
  Future<void> markFeedSeen(DateTime at) async {
    if (!_signedIn) return;
    try {
      await _remote.updatesSeen();
    } on AppException {
      // Counted again on the next load.
    }
  }
}
