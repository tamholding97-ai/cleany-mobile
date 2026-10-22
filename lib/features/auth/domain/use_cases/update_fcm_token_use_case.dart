import 'package:fpdart/fpdart.dart';

import '../../../../../core/errors/failure.dart';
import '../../../../../core/use_cases/use_case.dart';
import '../repositories/auth_repo.dart';

class UpdateFcmTokenUseCase extends UseCaseParam<bool, String> {
  UpdateFcmTokenUseCase(this.authRepo);

  final AuthRepo authRepo;

  @override
  Future<Either<Failure, bool>> call(String fcmToken) {
    return authRepo.updateFcmToken(fcmToken);
  }
}
