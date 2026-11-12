import '../../../../core/network/api_result.dart';
import '../../../../core/network/network_exception.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/entities/legal_document.dart';
import '../../domain/repositories/legal_repository.dart';
import '../datasources/legal_remote_data_source.dart';

class ApiLegalRepository implements LegalRepository {
  ApiLegalRepository(this._remote);

  final LegalRemoteDataSource _remote;

  Future<ApiResult<T>> _guard<T>(Future<T> Function() call) async {
    try {
      return ApiResult.success(await call());
    } on AppException catch (e) {
      return ApiResult.error(e);
    } catch (e) {
      return ApiResult.error(UnknownException(e.toString()));
    }
  }

  @override
  Future<ApiResult<LegalDocument>> document(String kind) =>
      _guard(() => _remote.document(kind));

  @override
  Future<ApiResult<List<PendingLegal>>> pending() => _guard(_remote.pending);

  @override
  Future<ApiResult<List<PendingLegal>>> accept(String kind, int version) =>
      _guard(() => _remote.accept(kind, version));
}
