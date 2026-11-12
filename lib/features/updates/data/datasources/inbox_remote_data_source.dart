import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_envelope.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/inbox_entities.dart';

/// One page of the member's inbox, with the badge's count.
typedef InboxPage = ({List<AppNotification> items, int unreadCount});

class InboxRemoteDataSource {
  InboxRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  /// `GET /notifications`: newest first.
  Future<InboxPage> page({int page = 1, int pageSize = 50}) =>
      _dioClient.unwrap(
        () => _dioClient.get(
          ApiEndpoints.notifications,
          queryParameters: {'page': page, 'pageSize': pageSize},
        ),
        fromJson: (json) {
          final m = json as Map;
          return (
            items: [
              for (final x
                  in m['items'] is List ? m['items'] as List : const [])
                if (x is Map) notificationFromJson(x),
            ],
            unreadCount: int.tryParse('${m['unreadCount']}') ?? 0,
          );
        },
      );

  Future<void> read(String id) => _dioClient.unwrapVoid(
    () => _dioClient.post(ApiEndpoints.notificationRead(id)),
  );

  Future<void> readAll() => _dioClient.unwrapVoid(
    () => _dioClient.post(ApiEndpoints.notificationsReadAll),
  );
}

/// The API's `InboxItem`. Its `data` keys arrive in the push payload too;
/// a booking's id or reference there opens it from the inbox.
AppNotification notificationFromJson(Map<dynamic, dynamic> json) {
  final raw = json['data'];
  final data = <String, String>{
    if (raw is Map)
      for (final e in raw.entries)
        if (e.value != null) '${e.key}': '${e.value}',
  };
  return AppNotification(
    id: '${json['id']}',
    kind: json['kind']?.toString() ?? 'admin_message',
    at: DateTime.tryParse('${json['createdAt']}') ?? DateTime.now(),
    read: json['read'] == true,
    title: json['title']?.toString() ?? '',
    body: json['body']?.toString() ?? '',
    data: data,
    bookingId: data['bookingId'] ?? data['booking_id'],
    ref: data['ref'],
  );
}
