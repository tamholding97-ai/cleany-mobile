import 'package:dio/dio.dart' show Options;

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_envelope.dart';
import '../../../../core/network/dio_client.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/entities/legal_document.dart';

class LegalRemoteDataSource {
  LegalRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  static List<PendingLegal> _pending(dynamic json) => [
    for (final p in ((json as Map)['pending'] as List?) ?? const [])
      if (p is Map)
        PendingLegal(
          kind: '${p['kind']}',
          version: int.tryParse('${p['version']}') ?? 0,
        ),
  ];

  /// `GET /legal/{kind}`: public, and answers in maintenance mode too.
  Future<LegalDocument> document(String kind) => _dioClient.unwrap(
    () => _dioClient.get(
      ApiEndpoints.legal(kind),
      options: Options(extra: {'skipAuth': true}),
    ),
    fromJson: (json) => LegalDocument.fromJson(json as Map),
  );

  Future<List<PendingLegal>> pending() => _dioClient.unwrap(
    () => _dioClient.get(ApiEndpoints.legalStatus),
    fromJson: _pending,
  );

  Future<List<PendingLegal>> accept(String kind, int version) =>
      _dioClient.unwrap(
        () => _dioClient.post(
          ApiEndpoints.legalAccept,
          data: {'kind': kind, 'version': version},
        ),
        fromJson: _pending,
      );
}
