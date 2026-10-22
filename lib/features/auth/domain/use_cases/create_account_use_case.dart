import 'package:fpdart/fpdart.dart';

import '../../../../../core/errors/failure.dart';
import '../../../../../core/use_cases/use_case.dart';
import '../../../../../models/user_model.dart';
import '../entities/create_account_params.dart';
import '../repositories/auth_repo.dart';

class CreateAccountUseCase
    extends UseCaseParam<UserAuthResponseModel, CreateAccountParams> {
  final AuthRepo authRepo;

  CreateAccountUseCase(this.authRepo);

  @override
  Future<Either<Failure, UserAuthResponseModel>> call(
      CreateAccountParams param) {
    return authRepo.createAccount(param);
  }
}
