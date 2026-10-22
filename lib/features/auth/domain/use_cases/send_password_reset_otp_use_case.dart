import 'package:fpdart/fpdart.dart';

import '../../../../../core/errors/failure.dart';
import '../../../../../core/use_cases/use_case.dart';
import '../entities/password_reset_entities.dart';
import '../repositories/auth_repo.dart';

class SendPasswordResetOtpUseCase
    extends UseCaseParam<PasswordResetOtpResult, String> {
  SendPasswordResetOtpUseCase(this._repo);

  final AuthRepo _repo;

  @override
  Future<Either<Failure, PasswordResetOtpResult>> call(String email) {
    return _repo.sendPasswordResetOtp(email);
  }
}
