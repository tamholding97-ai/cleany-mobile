import '../../../../core/network/api_result.dart';
import '../../../../core/network/paged.dart';
import '../entities/support_entities.dart';

/// The prototype's `support`.
abstract interface class SupportRepository {
  /// Writing back to Cleany on a request (the API's conversation).
  bool get supportsReplies;

  /// One page of the member's requests, latest activity first.
  Future<ApiResult<Paged<Ticket>>> page({int page = 1, int pageSize = 20});

  /// One request with its photos and conversation.
  Future<ApiResult<Ticket>> detail(String id);

  /// Adds to the conversation (a resolved request opens again); answers the
  /// request as it is now.
  Future<ApiResult<Ticket>> reply(String id, String body);

  /// Fails with validation on `type`, `description` or `contactPhone`.
  Future<ApiResult<Ticket>> create({
    String? bookingId,
    String? shopOrderId,
    required String? type,
    required String description,
    List<String> photos,
    String? contactPhone,
  });

  /// A request customer care picked up (`ticket_review`, 12s after sending).
  Stream<Ticket> get reviewed;
}
