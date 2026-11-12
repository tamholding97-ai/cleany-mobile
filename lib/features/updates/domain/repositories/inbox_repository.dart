import '../../../../core/network/api_result.dart';
import '../../../../core/network/paged.dart';
import '../entities/inbox_entities.dart';

/// The prototype's `inbox` and `feed`.
abstract interface class InboxRepository {
  /// The member's notifications, newest first; empty for a guest.
  Future<ApiResult<InboxState>> load({required bool signedIn});

  /// Page [page] of the notifications (`GET /notifications?page=`);
  /// [load] read page 1.
  Future<ApiResult<Paged<AppNotification>>> notifications(int page);

  /// Page [page] of offers, news and tips (`GET /updates?page=`).
  Future<ApiResult<Paged<({FeedItem item, DateTime at})>>> feed(int page);

  /// `notify`: adds one to the top and answers it; null when the inbox is
  /// the server's (`GET /notifications`), which keeps only its own.
  AppNotification? add(AppNotification draft);

  Future<void> read(String id);

  Future<void> readAll();

  Future<void> markFeedSeen(DateTime at);
}
