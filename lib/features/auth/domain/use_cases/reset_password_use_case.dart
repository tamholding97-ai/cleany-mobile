import 'package:fpdart/fpdart.dart';

import '../../../../../core/errors/failure.dart';
import '../../../../../core/use_cases/use_case.dart';
import '../entities/password_reset_entities.dart';
import '../repositories/auth_repo.dart';

class ResetPasswordUseCase
    extends UseCaseParam<Unit, ResetPasswordParams> {
  ResetPasswordUseCase(this._repo);

  final AuthRepo _repo;

  @override
  Future<Either<Failure, Unit>> call(ResetPasswordParams params) {
    return _repo.resetPassword(params);
  }
}
