import 'package:Cleany/helper/locale_helper.dart';

class NotificationsMeta {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  const NotificationsMeta({
    this.currentPage = 1,
    this.lastPage = 1,
    this.perPage = 15,
    this.total = 0,
  });

  factory NotificationsMeta.fromJson(Map<String, dynamic> json) =>
      NotificationsMeta(
        currentPage: _int(json['current_page']) ?? 1,
        lastPage: _int(json['last_page']) ?? 1,
        perPage: _int(json['per_page']) ?? 15,
        total: _int(json['total']) ?? 0,
      );

  static int? _int(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    return int.tryParse(v.toString());
  }
}

/// Single row from `GET /notifications` (fields vary by backend).
class AppNotification {
  final int? id;
  final String? title;
  final String? titleAr;
  final String? body;
  final String? bodyAr;
  final String? type;
  final String? typeAr;
  final bool read;
  final String? readAt;
  final DateTime? createdAt;
  final Map<String, dynamic>? payload;

  AppNotification({
    this.id,
    this.title,
    this.titleAr,
    this.body,
    this.bodyAr,
    this.type,
    this.typeAr,
    required this.read,
    this.readAt,
    this.createdAt,
    this.payload,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final ra = json['read_at'];
    final readAtStr = ra == null ? '' : ra.toString().trim();
    final hasReadAt =
        readAtStr.isNotEmpty && readAtStr.toLowerCase() != 'null';
    final isReadFlag = json['is_read'];
    final read = hasReadAt ||
        isReadFlag == true ||
        isReadFlag == 1 ||
        isReadFlag == '1';

    Map<String, dynamic>? payload;
    final rawData = json['data'];
    if (rawData is Map) {
      payload = Map<String, dynamic>.from(rawData);
    }

    return AppNotification(
      id: _parseId(json['id']),
      title: json['title']?.toString() ?? json['subject']?.toString(),
      titleAr: json['title_ar']?.toString() ?? json['subject_ar']?.toString(),
      body: json['body']?.toString() ??
          json['message']?.toString() ??
          json['content']?.toString(),
      bodyAr: json['body_ar']?.toString() ??
          json['message_ar']?.toString() ??
          json['content_ar']?.toString(),
      type: json['type']?.toString(),
      typeAr: json['type_ar']?.toString(),
      read: read,
      readAt: hasReadAt ? readAtStr : null,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.tryParse(json['created_at'].toString()),
      payload: payload,
    );
  }

  static int? _parseId(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    return int.tryParse(v.toString());
  }

  String get localizedTitle {
    if (LocaleHelper.isArabic()) {
      return titleAr ?? title ?? '';
    }
    return title ?? titleAr ?? '';
  }

  String get localizedBody {
    if (LocaleHelper.isArabic()) {
      return bodyAr ?? body ?? '';
    }
    return body ?? bodyAr ?? '';
  }

  String get localizedType {
    if (LocaleHelper.isArabic()) {
      return typeAr ?? type ?? '';
    }
    return type ?? typeAr ?? '';
  }
}

class NotificationsListPage {
  final List<AppNotification> items;
  final NotificationsMeta meta;
  final String message;
  final String? messageAr;

  const NotificationsListPage({
    required this.items,
    required this.meta,
    this.message = '',
    this.messageAr,
  });

  factory NotificationsListPage.empty() => const NotificationsListPage(
        items: [],
        meta: NotificationsMeta(),
        message: '',
        messageAr: null,
      );

  factory NotificationsListPage.fromResponse(Map<String, dynamic> json) {
    final raw = json['data'];
    final list = raw is List ? raw : <dynamic>[];
    final items = list
        .map((e) => AppNotification.fromJson(
              Map<String, dynamic>.from(e as Map),
            ))
        .toList();

    final metaRaw = json['meta'];
    final meta = metaRaw is Map<String, dynamic>
        ? NotificationsMeta.fromJson(metaRaw)
        : const NotificationsMeta();

    return NotificationsListPage(
      items: items,
      meta: meta,
      message: json['message']?.toString() ?? '',
      messageAr: json['message_ar']?.toString(),
    );
  }

  String get localizedMessage {
    if (LocaleHelper.isArabic()) {
      return messageAr ?? message;
    }
    return message;
  }
}
