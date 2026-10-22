import 'package:Cleany/config/support_contact_fallback.dart';

import '../../domain/entities/app_contact_channels.dart';

class AppContactChannelsModel {
  const AppContactChannelsModel({
    required this.supportEmail,
    required this.supportPhone,
    required this.whatsappRaw,
  });

  final String? supportEmail;
  final String? supportPhone;
  final String? whatsappRaw;

  AppContactChannels toEntity() => AppContactChannels(
        supportEmail: supportEmail,
        supportPhone: supportPhone,
        whatsappRaw: whatsappRaw,
      );

  /// Handles API payloads: `{ "data": [ { "type":"email"|"phone"|"whatsapp", "value": "..." } ] }`,
  /// a bare JSON array, or legacy `{ "data": { "email": … } }`.
  static AppContactChannelsModel fromResponse(dynamic root) {
    List<dynamic>? typedRows;

    if (root is List) {
      typedRows = root;
    } else if (root is Map) {
      final map = Map<String, dynamic>.from(root);
      final data = map['data'];
      if (data is List) {
        typedRows = data;
      } else {
        return _fromLegacyMap(map);
      }
    }

    if (typedRows != null) {
      return _fromTypedEntries(typedRows).mergeFallback();
    }

    return fallback();
  }

  AppContactChannelsModel mergeFallback() {
    return AppContactChannelsModel(
      supportEmail: _withFallback(supportEmail, SupportContactFallback.supportEmail),
      supportPhone:
          _withFallbackNullable(supportPhone, SupportContactFallback.phoneDigits),
      whatsappRaw: _withFallbackNullable(
        whatsappRaw,
        SupportContactFallback.whatsappPhoneDigits,
      ),
    );
  }

  static AppContactChannelsModel _fromLegacyMap(Map<String, dynamic> root) {
    final data = root['data'];
    final Map<String, dynamic> map =
        data is Map ? Map<String, dynamic>.from(data) : root;

    final email = _firstNonEmptyString(map, const [
      'email',
      'support_email',
      'contact_email',
    ]);
    final phone = _firstNonEmptyString(map, const [
      'phone',
      'whatsapp',
      'whatsapp_phone',
      'whatsapp_number',
      'mobile',
    ]);

    return AppContactChannelsModel(
      supportEmail: _trimOrNull(email),
      supportPhone: null,
      whatsappRaw: _trimOrNull(phone),
    ).mergeFallback();
  }

  static AppContactChannelsModel _fromTypedEntries(List<dynamic> rows) {
    String? email;
    String? phone;
    String? whatsapp;

    for (final item in rows) {
      if (item is! Map) continue;
      final map = Map<String, dynamic>.from(item);
      final type = map['type']?.toString().trim().toLowerCase();
      final value = map['value']?.toString().trim();
      if (type == null || value == null || value.isEmpty) continue;
      switch (type) {
        case 'email':
          email ??= value;
          break;
        case 'phone':
          phone ??= value;
          break;
        case 'whatsapp':
          whatsapp ??= value;
          break;
        default:
          break;
      }
    }

    return AppContactChannelsModel(
      supportEmail: _trimOrNull(email),
      supportPhone: _trimOrNull(phone),
      whatsappRaw: _trimOrNull(whatsapp),
    );
  }

  static AppContactChannelsModel fallback() =>
      const AppContactChannelsModel(
        supportEmail: null,
        supportPhone: null,
        whatsappRaw: null,
      ).mergeFallback();

  static String? _firstNonEmptyString(
    Map<String, dynamic> map,
    List<String> keys,
  ) {
    for (final k in keys) {
      final v = map[k];
      if (v == null) continue;
      final s = v.toString().trim();
      if (s.isNotEmpty) return s;
    }
    return null;
  }

  static String? _withFallback(String? fromApi, String fallbackConst) {
    final a = fromApi?.trim();
    if (a != null && a.isNotEmpty) return a;
    return _trimOrNull(fallbackConst);
  }

  static String? _withFallbackNullable(String? fromApi, String fallbackConst) {
    final a = fromApi?.trim();
    if (a != null && a.isNotEmpty) return a;
    return _trimOrNull(fallbackConst);
  }

  static String? _trimOrNull(String? value) {
    if (value == null) return null;
    final t = value.trim();
    return t.isEmpty ? null : t;
  }
}
