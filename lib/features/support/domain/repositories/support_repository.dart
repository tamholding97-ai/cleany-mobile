import '../../../../core/network/api_result.dart';
import '../entities/support_entities.dart';

/// The prototype's `support`.
abstract interface class SupportRepository {
  /// Newest first.
  Future<ApiResult<List<Ticket>>> list();

  /// Fails with validation on `type`, `description` or `contactPhone`.
  Future<ApiResult<Ticket>> create({
    String? bookingId,
    required String? type,
    required String description,
    List<String> photos,
    String? contactPhone,
  });

  /// A request customer care picked up (`ticket_review`, 12s after sending).
  Stream<Ticket> get reviewed;
}
