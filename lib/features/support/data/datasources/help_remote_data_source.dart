import 'package:dio/dio.dart' show Options;

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_envelope.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/i18n.dart';
import '../../domain/entities/support_entities.dart';

class HelpRemoteDataSource {
  HelpRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  /// No sign-in needed.
  Future<HelpContent> help() => _dioClient.unwrap(
    () => _dioClient.get(
      ApiEndpoints.support,
      options: Options(extra: {'skipAuth': true}),
    ),
    fromJson: (json) => helpFromJson(json as Map),
  );

  Future<void> sendFeedback({required String type, required String message}) =>
      _dioClient.unwrapVoid(
        () => _dioClient.post(
          ApiEndpoints.feedback,
          data: {'type': type, 'message': message},
        ),
      );
}

/// `GET /support`'s `data`.
HelpContent helpFromJson(Map<dynamic, dynamic> json) {
  List<dynamic> list(Object? v) => v is List ? v : const [];
  Map<dynamic, dynamic> map(Object? v) => v is Map ? v : const {};
  String? str(Object? v) {
    final s = v?.toString().trim() ?? '';
    return s.isEmpty ? null : s;
  }

  int? n(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}');
  final contact = json['contact'];
  final limits = map(json['limits']);
  return HelpContent(
    faqs: [
      for (final f in list(json['faqs']))
        if (f is Map)
          HelpFaq(
            id: '${f['id']}',
            question: f['question']?.toString() ?? '',
            answer: f['answer']?.toString() ?? '',
            category: str(f['category']),
          ),
    ],
    faqCategories: [
      for (final c in list(json['faqCategories']))
        if (str(map(c)['key']) case final key?)
          (key: key, name: str(map(c)['name']) ?? key),
    ],
    contact: contact is Map
        ? HelpContact(
            title: contact['title']?.toString() ?? '',
            text: contact['text']?.toString() ?? '',
            email: contact['email']?.toString() ?? '',
            tips: [for (final t in list(contact['tips'])) '$t'],
            phone: str(contact['phone']),
            whatsapp: str(contact['whatsapp']),
            address: str(contact['address']),
            hours: str(contact['hours']),
          )
        : null,
    requestTypes: [
      for (final t in list(json['requestTypes']))
        if (str(map(t)['key']) case final key?)
          SupportRequestType(
            key: key,
            icon: str(map(t)['icon']) ?? 'chat',
            name: Bilingual(
              str(map(t)['name']) ?? key,
              str(map(t)['name']) ?? key,
            ),
            aboutBooking: map(t)['aboutBooking'] == true,
            aboutShopOrder: map(t)['aboutShopOrder'] == true,
          ),
    ],
    limits: SupportLimits(
      descriptionMin: n(map(limits['description'])['min']),
      descriptionMax: n(map(limits['description'])['max']),
      replyMax: n(map(limits['reply'])['max']),
      feedbackMin: n(map(limits['feedback'])['min']),
      feedbackMax: n(map(limits['feedback'])['max']),
      photos: n(limits['photos']),
      replyPhotos: n(limits['replyPhotos']),
      photoMb: n(limits['photoMb']),
    ),
  );
}
