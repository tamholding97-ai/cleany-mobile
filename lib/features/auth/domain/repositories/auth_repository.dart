import '../../../../core/network/api_result.dart';
import '../entities/user_entity.dart';

/// The Terms of use and Privacy policy versions shown at sign-up and
/// accepted there (`POST /auth/register` `acceptedLegal`).
typedef LegalAccepted = ({int terms, int privacy});

abstract interface class AuthRepository {
  /// Whether codes go by SMS. Sign up shows the mobile when they do, the
  /// email when they don't.
  bool get sendsCodesBySms;

  /// Password sign-in with an email or a Qatar mobile; stores the session.
  Future<ApiResult<UserEntity>> login({
    required String identifier,
    required String password,
  });

  /// Creates the account. The session is stored right away only if the
  /// email is already verified ([UserEntity.isEmailVerified]); otherwise
  /// [verifyEmail] stores it, so an unverified account never opens the app.
  Future<ApiResult<UserEntity>> createAccount({
    required String name,
    required String email,
    required String password,
    required String phone,
    String? fcmToken,
    String? profilePhotoPath,
    LegalAccepted? acceptedLegal,
  });

  /// Confirms the code for the account just created, or a one-time
  /// sign-in code; stores the session. [identifier] is the email or mobile
  /// it went to.
  Future<ApiResult<UserEntity>> verifyEmail({
    required String identifier,
    required String otp,
  });

  /// Sends a code by SMS or email (a new one for sign up, or to reset a
  /// password). Answers the same whether or not the account exists.
  Future<ApiResult<void>> sendOtp({required String identifier});

  /// Sends a one-time sign-in code. Fails with `no_account` for an unknown
  /// email or mobile, as sign-in by code must not pretend.
  Future<ApiResult<void>> requestLoginCode({required String identifier});

  /// Sets the new password and signs in with it; stores the session.
  Future<ApiResult<UserEntity>> resetPassword({
    required String identifier,
    required String otp,
    required String password,
  });

  Future<ApiResult<UserEntity>> getCurrentUser();

  Future<ApiResult<UserEntity>> updateAccount({
    required String name,
    required String email,
    required String phone,
    String? password,
    String? profilePhotoPath,
  });

  Future<ApiResult<void>> updateFcmToken(String fcmToken);

  /// Revokes the session server-side (best effort), then clears it locally.
  Future<void> logout();

  /// Deletes the account on the server, then clears the session locally.
  Future<ApiResult<void>> deleteAccount();
}
