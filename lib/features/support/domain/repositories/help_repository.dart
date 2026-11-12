import '../../../../core/network/api_result.dart';
import '../entities/support_entities.dart';

/// Help & Support from the API, and one-way feedback.
abstract interface class HelpRepository {
  /// `GET /support`: the FAQs and the Contact Support screen.
  Future<ApiResult<HelpContent>> help();

  /// `POST /feedback`: [type] is `issue`, `improvement` or `general`;
  /// [message] 10–1000 characters. Nothing comes back but "received".
  Future<ApiResult<void>> sendFeedback({
    required String type,
    required String message,
  });
}
