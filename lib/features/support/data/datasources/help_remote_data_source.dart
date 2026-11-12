import 'package:dio/dio.dart' show Options;

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_envelope.dart';
import '../../../../core/network/dio_client.dart';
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
  final contact = json['contact'];
  return HelpContent(
    faqs: [
      for (final f in json['faqs'] is List ? json['faqs'] as List : const [])
        if (f is Map)
          HelpFaq(
            id: '${f['id']}',
            question: f['question']?.toString() ?? '',
            answer: f['answer']?.toString() ?? '',
          ),
    ],
    contact: contact is Map
        ? HelpContact(
            title: contact['title']?.toString() ?? '',
            text: contact['text']?.toString() ?? '',
            email: contact['email']?.toString() ?? '',
            tips: [
              for (final t
                  in contact['tips'] is List
                      ? contact['tips'] as List
                      : const [])
                '$t',
            ],
          )
        : null,
  );
}
