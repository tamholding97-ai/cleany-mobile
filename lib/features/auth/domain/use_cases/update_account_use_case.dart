import 'package:fpdart/fpdart.dart';

import '../../../../../core/errors/failure.dart';
import '../../../../../core/use_cases/use_case.dart';
import '../../../../../models/user_model.dart';
import '../entities/update_account_params.dart';
import '../repositories/auth_repo.dart';

class UpdateAccountUseCase
    extends UseCaseParam<UserModel, UpdateAccountParams> {
  final AuthRepo authRepo;

  UpdateAccountUseCase(this.authRepo);

  @override
  Future<Either<Failure, UserModel>> call(UpdateAccountParams param) {
    return authRepo.updateAccount(param);
  }
}
