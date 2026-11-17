import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_envelope.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/network_exception.dart';
import '../models/user_model.dart';

/// A sign-in's answer (`AuthResult`): the tokens and who they belong to.
typedef AuthSession = ({String token, String? refreshToken, UserModel user});

/// Which of the two the API's auth bodies take: exactly one of `email` /
/// `phone` (`EMAIL_OR_PHONE_REQUIRED` otherwise).
typedef AuthIdentifier = ({String? email, String? phone});

/// `POST /auth/*`, `/profile`, `/devices/register` — see
/// `docs/api/app-api.openapi.json`. Codes are valid one minute and are sent
/// again by calling the same send endpoint after `resendAfterSeconds`.
class AuthRemoteDataSource {
  AuthRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  static final _public = Options(extra: {'skipAuth': true});

  static Map<String, dynamic> _id(AuthIdentifier id) => {
    'email': ?id.email,
    'phone': ?id.phone,
  };

  Future<AuthSession> login({
    required AuthIdentifier identifier,
    required String password,
  }) => _dioClient.unwrap(
    () => _dioClient.post(
      ApiEndpoints.login,
      data: {..._id(identifier), 'password': password},
      options: _public,
    ),
    fromJson: _session,
  );

  /// Sign up, step 1: sends a code; no account exists yet. [identifier]
  /// carries the mobile **and** the email (the one exception to "exactly
  /// one"): the code goes to the mobile by SMS, the email is confirmed
  /// later. [acceptedLegal]: the Terms / Privacy versions the sign-up
  /// screen showed, so the new member isn't asked to accept them again.
  Future<void> register({
    required String name,
    required AuthIdentifier identifier,
    required String password,
    ({int terms, int privacy})? acceptedLegal,
  }) => _dioClient.unwrapVoid(
    () => _dioClient.post(
      ApiEndpoints.register,
      data: {
        'name': name,
        ..._id(identifier),
        'password': password,
        if (acceptedLegal != null)
          'acceptedLegal': {
            'terms': acceptedLegal.terms,
            'privacy': acceptedLegal.privacy,
          },
      },
      options: _public,
    ),
  );

  /// Sign up, step 2: creates the account and signs in.
  Future<AuthSession> verifyRegistration({
    required AuthIdentifier identifier,
    required String code,
  }) => _dioClient.unwrap(
    () => _dioClient.post(
      ApiEndpoints.registerVerify,
      data: {..._id(identifier), 'code': code},
      options: _public,
    ),
    fromJson: _session,
  );

  /// Sign in with a code, step 1.
  Future<void> sendLoginCode(AuthIdentifier identifier) =>
      _dioClient.unwrapVoid(
        () => _dioClient.post(
          ApiEndpoints.otpSend,
          data: _id(identifier),
          options: _public,
        ),
      );

  /// Sign in with a code, step 2.
  Future<AuthSession> verifyLoginCode({
    required AuthIdentifier identifier,
    required String code,
  }) => _dioClient.unwrap(
    () => _dioClient.post(
      ApiEndpoints.otpVerify,
      data: {..._id(identifier), 'code': code},
      options: _public,
    ),
    fromJson: _session,
  );

  /// Forgot password: sends a code to the email or mobile.
  Future<void> forgotPassword(AuthIdentifier identifier) =>
      _dioClient.unwrapVoid(
        () => _dioClient.post(
          ApiEndpoints.forgotPassword,
          data: _id(identifier),
          options: _public,
        ),
      );

  /// Forgot password: sets [newPassword] with the code. Every device is
  /// signed out; the app then signs in with the new password.
  Future<void> resetPassword({
    required AuthIdentifier identifier,
    required String code,
    required String newPassword,
  }) => _dioClient.unwrapVoid(
    () => _dioClient.post(
      ApiEndpoints.resetPassword,
      data: {..._id(identifier), 'code': code, 'newPassword': newPassword},
      options: _public,
    ),
  );

  Future<UserModel> getProfile() => _dioClient.unwrap(
    () => _dioClient.get(ApiEndpoints.profile),
    fromJson: (json) => UserModel.fromJson(json as Map<String, dynamic>),
  );

  /// Only the name changes here: a new email or mobile is confirmed with a
  /// code first (`/profile/email`, `/profile/phone`).
  Future<UserModel> updateName(String name) => _dioClient.unwrap(
    () => _dioClient.patch(ApiEndpoints.profile, data: {'name': name}),
    fromJson: (json) => UserModel.fromJson(json as Map<String, dynamic>),
  );

  /// `X-Device-Id` / `X-Platform` come from `AppHeadersInterceptor`.
  Future<void> registerDevice(String fcmToken) => _dioClient.unwrapVoid(
    () => _dioClient.post(
      ApiEndpoints.devicesRegister,
      data: {'fcmToken': fcmToken},
      // In the background: never a toast.
      options: DioClient.silent(),
    ),
  );

  /// Always succeeds on the server; the refresh token stops working.
  Future<void> logout(String refreshToken) => _dioClient.post(
    ApiEndpoints.logout,
    data: {'refreshToken': refreshToken},
    // Signing out goes on anyway: no toast.
    options: DioClient.silent(_public),
  );

  /// `DELETE /profile`; [password] is required when the account has one.
  Future<void> deleteAccount({String? password, String? reason}) =>
      _dioClient.unwrapVoid(
        () => _dioClient.delete(
          ApiEndpoints.profile,
          data: {
            'confirm': true,
            'password': ?password,
            if (reason != null && reason.isNotEmpty) 'reason': reason,
          },
        ),
      );

  /// The tokens and the member. The customer app has no two-factor
  /// sign-in: a reply without tokens is an error.
  static AuthSession _session(dynamic json) {
    final data = json as Map<String, dynamic>;
    final token = data['accessToken']?.toString();
    final member = data['member'];
    if (token == null || token.isEmpty || member is! Map<String, dynamic>) {
      throw const UnknownException();
    }
    return (
      token: token,
      refreshToken: data['refreshToken']?.toString(),
      user: UserModel.fromJson({
        ...member,
        if (data['mustChangePassword'] != null)
          'mustChangePassword': data['mustChangePassword'],
      }),
    );
  }
}
