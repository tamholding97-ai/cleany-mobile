import '../../../../core/network/api_result.dart';
import '../../../../core/network/network_exception.dart';
import '../../domain/entities/inbox_entities.dart';
import '../../domain/repositories/inbox_repository.dart';
import '../datasources/inbox_remote_data_source.dart';

/// The member's inbox from the API (`GET /notifications`, the first 50,
/// newest first). It has no offers, news and tips feed: [InboxState.hasFeed]
/// is false and the feed stays empty.
class ApiInboxRepository implements InboxRepository {
  ApiInboxRepository(this._remote);

  final InboxRemoteDataSource _remote;

  static final _epoch = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  Future<ApiResult<InboxState>> load({required bool signedIn}) async {
    if (!signedIn) {
      return ApiResult.success(
        InboxState(
          items: const [],
          feed: const [],
          feedSeenAt: _epoch,
          hasFeed: false,
        ),
      );
    }
    try {
      final page = await _remote.page();
      return ApiResult.success(
        InboxState(
          items: page.items,
          feed: const [],
          feedSeenAt: _epoch,
          hasFeed: false,
          unreadTotal: page.unreadCount,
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
  Future<void> markFeedSeen(DateTime at) async {}
}
