import '../../../../core/network/api_result.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../entities/legal_document.dart';

abstract interface class LegalRepository {
  /// The latest version; no sign-in needed.
  Future<ApiResult<LegalDocument>> document(String kind);

  /// What the signed-in member still has to accept.
  Future<ApiResult<List<PendingLegal>>> pending();

  /// Accepts the [version] shown; answers what's still pending.
  Future<ApiResult<List<PendingLegal>>> accept(String kind, int version);
}
