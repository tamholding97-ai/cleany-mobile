import 'dart:io';

import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_envelope.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/paged.dart';

Map<String, dynamic> _map(Object? v) =>
    v is Map ? v.cast<String, dynamic>() : const <String, dynamic>{};

/// Support requests (`/support-requests`, Bearer).
class SupportRequestsRemoteDataSource {
  SupportRequestsRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  /// One page, latest activity first.
  Future<Paged<Map<String, dynamic>>> list({int page = 1, int pageSize = 20}) =>
      _dioClient.unwrapPaged(
        () => _dioClient.get(
          ApiEndpoints.supportRequests,
          queryParameters: {'page': page, 'pageSize': pageSize},
        ),
        item: (j) => j,
      );

  Future<Map<String, dynamic>> detail(String id) => _dioClient.unwrap(
    () => _dioClient.get(ApiEndpoints.supportRequest(id)),
    fromJson: _map,
  );

  /// JSON without photos; `multipart/form-data` with up to 4 [photos]
  /// (paths on this device).
  Future<Map<String, dynamic>> create({
    required String type,
    required String description,
    String? bookingId,
    String? shopOrderId,
    String? contactPhone,
    List<String> photos = const [],
  }) async {
    final fields = <String, dynamic>{
      'type': type,
      'description': description,
      'bookingId': ?bookingId,
      'shopOrderId': ?shopOrderId,
      'contactPhone': ?contactPhone,
    };
    final files = [
      for (final p in photos.take(4))
        if (p.startsWith('/') && File(p).existsSync()) p,
    ];
    final Object data = files.isEmpty
        ? fields
        : FormData.fromMap({
            ...fields,
            'photos': [for (final p in files) await MultipartFile.fromFile(p)],
          });
    return _dioClient.unwrap(
      () => _dioClient.post(ApiEndpoints.supportRequests, data: data),
      fromJson: _map,
    );
  }

  /// Answers the request's new `status`.
  Future<Map<String, dynamic>> message(String id, String body) =>
      _dioClient.unwrap(
        () => _dioClient.post(
          ApiEndpoints.supportRequestMessages(id),
          data: {'body': body},
        ),
        fromJson: _map,
      );

  /// A request's photo (WebP), as bytes: it needs the Bearer token.
  Future<List<int>> photo(String id, String photoId) async {
    final r = await _dioClient.get(
      ApiEndpoints.supportRequestPhoto(id, photoId),
      options: Options(responseType: ResponseType.bytes),
    );
    final data = r.data;
    return data is List<int> ? data : const [];
  }
}
