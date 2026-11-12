import '../../../../core/network/api_result.dart';
import '../entities/inbox_entities.dart';

/// The prototype's `inbox` and `feed`.
abstract interface class InboxRepository {
  /// The member's notifications, newest first; empty for a guest.
  Future<ApiResult<InboxState>> load({required bool signedIn});

  /// `notify`: adds one to the top and answers it; null when the inbox is
  /// the server's (`GET /notifications`), which keeps only its own.
  AppNotification? add(AppNotification draft);

  Future<void> read(String id);

  Future<void> readAll();

  Future<void> markFeedSeen(DateTime at);
}
