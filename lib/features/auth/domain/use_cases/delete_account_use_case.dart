import 'package:fpdart/fpdart.dart';

import '../../../../../core/errors/failure.dart';
import '../../../../../core/use_cases/use_case.dart';
import '../repositories/auth_repo.dart';

class DeleteAccountUseCase extends UseCaseNoParam<bool> {
  DeleteAccountUseCase(this.authRepo);

  final AuthRepo authRepo;

  @override
  Future<Either<Failure, bool>> call() {
    return authRepo.deleteAccount();
  }
}
