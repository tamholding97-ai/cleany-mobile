import '../../../../core/network/api_result.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  const LoginUseCase(this._repository);

  final AuthRepository _repository;

  Future<ApiResult<UserEntity>> call({
    required String identifier,
    required String password,
  }) => _repository.login(identifier: identifier, password: password);
}

class VerifyEmailUseCase {
  const VerifyEmailUseCase(this._repository);

  final AuthRepository _repository;

  Future<ApiResult<UserEntity>> call({
    required String identifier,
    required String otp,
  }) => _repository.verifyEmail(identifier: identifier, otp: otp);
}

class SendOtpUseCase {
  const SendOtpUseCase(this._repository);

  final AuthRepository _repository;

  Future<ApiResult<void>> call({required String identifier}) =>
      _repository.sendOtp(identifier: identifier);
}

class RequestLoginCodeUseCase {
  const RequestLoginCodeUseCase(this._repository);

  final AuthRepository _repository;

  Future<ApiResult<void>> call({required String identifier}) =>
      _repository.requestLoginCode(identifier: identifier);
}

class ResetPasswordUseCase {
  const ResetPasswordUseCase(this._repository);

  final AuthRepository _repository;

  Future<ApiResult<UserEntity>> call({
    required String identifier,
    required String otp,
    required String password,
  }) => _repository.resetPassword(
    identifier: identifier,
    otp: otp,
    password: password,
  );
}

class CreateAccountUseCase {
  const CreateAccountUseCase(this._repository);

  final AuthRepository _repository;

  Future<ApiResult<UserEntity>> call({
    required String name,
    required String email,
    required String password,
    required String phone,
    String? fcmToken,
    String? profilePhotoPath,
    LegalAccepted? acceptedLegal,
  }) => _repository.createAccount(
    name: name,
    email: email,
    password: password,
    phone: phone,
    fcmToken: fcmToken,
    profilePhotoPath: profilePhotoPath,
    acceptedLegal: acceptedLegal,
  );
}

class UpdateAccountUseCase {
  const UpdateAccountUseCase(this._repository);

  final AuthRepository _repository;

  Future<ApiResult<UserEntity>> call({
    required String name,
    required String email,
    required String phone,
    String? password,
    String? profilePhotoPath,
  }) => _repository.updateAccount(
    name: name,
    email: email,
    phone: phone,
    password: password,
    profilePhotoPath: profilePhotoPath,
  );
}

class GetCurrentUserUseCase {
  const GetCurrentUserUseCase(this._repository);

  final AuthRepository _repository;

  Future<ApiResult<UserEntity>> call() => _repository.getCurrentUser();
}

class UpdateFcmTokenUseCase {
  const UpdateFcmTokenUseCase(this._repository);

  final AuthRepository _repository;

  Future<ApiResult<void>> call(String fcmToken) =>
      _repository.updateFcmToken(fcmToken);
}

class LogoutUseCase {
  const LogoutUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> call() => _repository.logout();
}

class DeleteAccountUseCase {
  const DeleteAccountUseCase(this._repository);

  final AuthRepository _repository;

  Future<ApiResult<void>> call() => _repository.deleteAccount();
}
