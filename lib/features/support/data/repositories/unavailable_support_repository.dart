import 'dart:async';

import '../../../../core/network/api_result.dart';
import '../../../../core/network/network_exception.dart';
import '../../domain/entities/support_entities.dart';
import '../../domain/repositories/support_repository.dart';

/// Support requests against the API, which has none yet: no requests, and
/// sending one fails with `unsupported`. The screens offer feedback
/// (`POST /feedback`) instead in API mode.
class UnavailableSupportRepository implements SupportRepository {
  @override
  Future<ApiResult<List<Ticket>>> list() async => const ApiResult.success([]);

  @override
  Future<ApiResult<Ticket>> create({
    String? bookingId,
    required String? type,
    required String description,
    List<String> photos = const [],
    String? contactPhone,
  }) async => const ApiResult.error(
    BadRequestException('Something went wrong', errorCode: 'unsupported'),
  );

  @override
  Stream<Ticket> get reviewed => const Stream.empty();
}
