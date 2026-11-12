import '../../../../core/network/api_result.dart';
import '../../../../core/network/network_exception.dart';
import '../../domain/entities/support_entities.dart';
import '../../domain/repositories/help_repository.dart';
import '../datasources/help_remote_data_source.dart';

class ApiHelpRepository implements HelpRepository {
  ApiHelpRepository(this._remote);

  final HelpRemoteDataSource _remote;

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
  Future<ApiResult<HelpContent>> help() => _guard(_remote.help);

  @override
  Future<ApiResult<void>> sendFeedback({
    required String type,
    required String message,
  }) => _guard(() => _remote.sendFeedback(type: type, message: message.trim()));
}
