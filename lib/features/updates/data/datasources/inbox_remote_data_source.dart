import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_envelope.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/i18n.dart' show Bilingual;
import '../../domain/entities/inbox_entities.dart';

/// One page of the member's inbox, with the badge's count.
typedef InboxPage = ({
  List<AppNotification> items,
  int unreadCount,
  bool hasMore,
});

/// A page reply's `pages` when it says, else `page * pageSize < total`.
bool pageHasMore(Map<dynamic, dynamic> m) {
  int? n(Object? v) => int.tryParse('${v ?? ''}');
  final page = n(m['page']) ?? 1;
  final pages = n(m['pages']);
  if (pages != null) return page < pages;
  final total = n(m['total']);
  final size = n(m['pageSize']);
  return total != null && size != null && page * size < total;
}

class InboxRemoteDataSource {
  InboxRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  /// `GET /notifications`: newest first.
  Future<InboxPage> page({int page = 1, int pageSize = 20}) =>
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
            hasMore: pageHasMore(m),
          );
        },
      );

  Future<void> read(String id) => _dioClient.unwrapVoid(
    // Marking a notice read is in the background: never a toast.
    () => _dioClient.post(
      ApiEndpoints.notificationRead(id),
      options: DioClient.silent(),
    ),
  );

  Future<void> readAll() => _dioClient.unwrapVoid(
    () => _dioClient.post(ApiEndpoints.notificationsReadAll),
  );

  /// `GET /updates`: offers, news and tips showing now, pinned first.
  /// Signed in, `unseen` and each item's `isNew` come too.
  Future<Map<String, dynamic>> updates({int page = 1, int pageSize = 20}) =>
      _dioClient.unwrap(
        () => _dioClient.get(
          ApiEndpoints.updates,
          queryParameters: {'page': page, 'pageSize': pageSize},
        ),
        fromJson: (json) => (json as Map).cast<String, dynamic>(),
      );

  /// Offers & news was opened: `unseen` back to 0.
  Future<void> updatesSeen() =>
      _dioClient.unwrapVoid(
        () => _dioClient.post(
          ApiEndpoints.updatesSeen,
          options: DioClient.silent(),
        ),
      );
}

/// `GET /updates`' items as feed cards, each with when it went out.
List<({FeedItem item, DateTime at})> feedFromJson(Map<String, dynamic> json) {
  final out = <({FeedItem item, DateTime at})>[];
  final items = json['items'];
  for (final x in items is List ? items : const []) {
    if (x is! Map) continue;
    final link = x['link'] is Map ? x['link'] as Map : const {};
    final kind = '${link['kind'] ?? ''}';
    final value = link['value']?.toString();
    final photo = x['photo'] is Map ? x['photo'] as Map : const {};
    final img = (photo['large'] ?? photo['medium'] ?? photo['small'])
        ?.toString();
    final at =
        DateTime.tryParse('${x['startsAt'] ?? x['createdAt'] ?? ''}') ??
        DateTime.fromMillisecondsSinceEpoch(0);
    out.add((
      item: FeedItem(
        id: '${x['id']}',
        kind: switch ('${x['kind']}') {
          'offer' || 'news' || 'tip' => '${x['kind']}',
          _ => 'news',
        },
        days: 0,
        providerId: kind == 'company' ? value : null,
        img: img != null && img.startsWith('http') ? img : null,
        title: Bilingual('${x['title'] ?? ''}', '${x['title'] ?? ''}'),
        body: Bilingual('${x['body'] ?? ''}', '${x['body'] ?? ''}'),
        ctaKind: switch (kind) {
          'category' || 'company' || 'url' when value != null => kind,
          _ => 'none',
        },
        ctaId: value,
        isNew: x['isNew'] == true,
      ),
      at: at,
    ));
  }
  return out;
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
    // `screen: shop_order` opens the order (QA D4).
    orderId: data['shopOrderId'],
    ticketId: data['supportRequestId'],
    ref: data['ref'],
    group: json['group']?.toString(),
  );
}

/// A tapped push's `data` (`InboxItem.data` with `notificationId`, `kind`
/// and `group`), as its notice.
AppNotification notificationFromPush(Map<String, dynamic> data) =>
    notificationFromJson({
      // The server sends `noticeId` (16 Nov); `notificationId` before.
      'id': data['noticeId'] ?? data['notificationId'] ?? '',
      'kind': data['kind'],
      'group': data['group'],
      'data': data,
    });
