import 'package:fpdart/fpdart.dart' show Either, Unit;
import '../../../../../core/errors/failure.dart';
import '../../../../../models/user_model.dart';
import '../entities/create_account_params.dart';
import '../entities/password_reset_entities.dart';
import '../entities/update_account_params.dart';

abstract class AuthRepo {
  Future<Either<Failure, UserAuthResponseModel>> login(
      Map<String, dynamic> data);

  Future<Either<Failure, bool>> logOut();

  Future<Either<Failure, bool>> deleteAccount();

  Future<Either<Failure, bool>> updateFcmToken(String fcmToken);

  Future<Either<Failure, UserAuthResponseModel>> register(
      Map<String, dynamic> data);

  Future<Either<Failure, UserAuthResponseModel>> createAccount(
      CreateAccountParams params);

  Future<Either<Failure, UserModel>> getMyProfile();

  Future<Either<Failure, UserModel>> updateAccount(UpdateAccountParams params);

  Future<Either<Failure, PasswordResetOtpResult>> sendPasswordResetOtp(
    String email,
  );

  Future<Either<Failure, Unit>> resetPassword(ResetPasswordParams params);
}
