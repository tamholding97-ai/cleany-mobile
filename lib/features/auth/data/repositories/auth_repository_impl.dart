import '../../../../core/network/api_result.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../../../core/storage/storage_manager.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/user_model.dart';
import 'sample_auth_repository.dart';

/// The Cleany API's sign-in (`/api/v1/auth/*`). Members sign up and sign in
/// with an email **or** a mobile number; codes go to whichever was used.
///
/// Sign up is two steps: `register` sends a code and nothing exists yet;
/// `register/verify` creates the account and signs in. Until then the
/// details stay in memory only, so the code screen can resend.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(
    this._remoteDataSource,
    this._storageManager, [
    SecureStorageService? secureStorage,
  ]) : _secureStorage = secureStorage ?? SecureStorageService();

  final AuthRemoteDataSource _remoteDataSource;
  final StorageManager _storageManager;
  final SecureStorageService _secureStorage;

  /// A sign-up waiting for its code: what to resend with ([body]: the
  /// mobile and the email together) and where the code went ([codeTo]).
  ({
    String name,
    AuthIdentifier body,
    AuthIdentifier codeTo,
    String password,
    LegalAccepted? legal,
  })?
  _pending;

  /// Sign-up sends the mobile and the email together; the code goes to the
  /// mobile by SMS, and the server emails the email's own confirmation
  /// (confirmed later from Profile, never blocking).
  @override
  bool get sendsCodesBySms => true;

  /// An email when it has an `@`, otherwise a Qatar mobile (+974 …).
  static AuthIdentifier identifierOf(String input) {
    final v = input.trim();
    if (v.contains('@')) return (email: v, phone: null);
    return (email: null, phone: SampleAuthRepository.normPhone(v) ?? v);
  }

  static bool _same(AuthIdentifier a, AuthIdentifier b) =>
      (a.email?.toLowerCase() ?? a.phone) ==
      (b.email?.toLowerCase() ?? b.phone);

  @override
  Future<ApiResult<UserEntity>> login({
    required String identifier,
    required String password,
  }) => _guard(
    () async => _store(
      await _remoteDataSource.login(
        identifier: identifierOf(identifier),
        password: password,
      ),
    ),
    context: _Ctx.login,
  );

  /// Sends the code; the member returned is not verified, so the code
  /// screen opens (`SignUpViewModel`). [fcmToken] and [profilePhotoPath]
  /// aren't part of the API's sign-up: the device registers after sign-in.
  ///
  /// `POST /auth/register` takes the mobile **and** the email together
  /// (guide §3.1): the code goes to the mobile by SMS; a number or an email
  /// already in use is a field error before any account exists.
  @override
  Future<ApiResult<UserEntity>> createAccount({
    required String name,
    required String email,
    required String password,
    required String phone,
    String? fcmToken,
    String? profilePhotoPath,
    LegalAccepted? acceptedLegal,
  }) => _guard(() async {
    final mobile = phone.trim().isEmpty ? null : identifierOf(phone).phone;
    final mail = email.trim().isEmpty ? null : email.trim();
    final AuthIdentifier body = (email: mail, phone: mobile);
    final AuthIdentifier codeTo = mobile != null
        ? (email: null, phone: mobile)
        : (email: mail, phone: null);
    await _remoteDataSource.register(
      name: name,
      identifier: body,
      password: password,
      acceptedLegal: acceptedLegal,
    );
    _pending = (
      name: name,
      body: body,
      codeTo: codeTo,
      password: password,
      legal: acceptedLegal,
    );
    return UserEntity(id: '', name: name, email: mail ?? '', phone: mobile);
  }, context: _Ctx.register);

  /// The sign-up's code when one is waiting for [identifier], otherwise a
  /// one-time sign-in code.
  @override
  Future<ApiResult<UserEntity>> verifyEmail({
    required String identifier,
    required String otp,
  }) => _guard(() async {
    final id = identifierOf(identifier);
    final pending = _pending;
    if (pending != null && _same(pending.codeTo, id)) {
      final session = await _remoteDataSource.verifyRegistration(
        identifier: pending.codeTo,
        code: otp.trim(),
      );
      _pending = null;
      return _store(session);
    }
    return _store(
      await _remoteDataSource.verifyLoginCode(identifier: id, code: otp.trim()),
    );
  }, context: _Ctx.code);

  /// Resends the sign-up code (calling `register` again replaces it) when
  /// one is waiting for [identifier]; otherwise the forgot-password code.
  @override
  Future<ApiResult<void>> sendOtp({required String identifier}) =>
      _guard(() async {
        final id = identifierOf(identifier);
        final pending = _pending;
        if (pending != null && _same(pending.codeTo, id)) {
          await _remoteDataSource.register(
            name: pending.name,
            identifier: pending.body,
            password: pending.password,
            acceptedLegal: pending.legal,
          );
          return;
        }
        await _remoteDataSource.forgotPassword(id);
      }, context: _Ctx.send);

  @override
  Future<ApiResult<void>> requestLoginCode({required String identifier}) =>
      _guard(
        () => _remoteDataSource.sendLoginCode(identifierOf(identifier)),
        context: _Ctx.loginCode,
      );

  /// Sets the new password with the code (every device is signed out),
  /// then signs in with it.
  @override
  Future<ApiResult<UserEntity>> resetPassword({
    required String identifier,
    required String otp,
    required String password,
  }) => _guard(() async {
    final id = identifierOf(identifier);
    await _remoteDataSource.resetPassword(
      identifier: id,
      code: otp.trim(),
      newPassword: password,
    );
    return _store(
      await _remoteDataSource.login(identifier: id, password: password),
    );
  }, context: _Ctx.reset);

  @override
  Future<ApiResult<UserEntity>> getCurrentUser() => _guard(() async {
    try {
      return await _saveProfile(await _remoteDataSource.getProfile());
    } on UnauthorizedException {
      rethrow;
    } on AppException {
      // Offline or a server hiccup: the last profile, when there is one.
      final saved = await _storageManager.readProfile();
      if (saved == null) rethrow;
      return UserModel.fromJson(saved);
    }
  });

  /// Only the name is saved here (`PATCH /profile`): a new email or mobile
  /// is confirmed with a code first, through the account's contact change.
  @override
  Future<ApiResult<UserEntity>> updateAccount({
    required String name,
    required String email,
    required String phone,
    String? password,
    String? profilePhotoPath,
  }) => _guard(
    () async => _saveProfile(await _remoteDataSource.updateName(name.trim())),
    context: _Ctx.profile,
  );

  @override
  Future<ApiResult<void>> updateFcmToken(String fcmToken) =>
      _guard(() => _remoteDataSource.registerDevice(fcmToken));

  @override
  Future<void> logout() async {
    try {
      final refreshToken = await _secureStorage.getRefreshToken();
      if (refreshToken != null) await _remoteDataSource.logout(refreshToken);
    } catch (_) {
      // Offline / already revoked — signing out locally still has to
      // happen.
    }
    await _storageManager.clearSession();
  }

  /// For accounts without a password (Google / Apple only); the profile's
  /// delete page sends the password for the others.
  @override
  Future<ApiResult<void>> deleteAccount() => _guard(() async {
    await _remoteDataSource.deleteAccount();
    await _storageManager.clearSession();
  });

  Future<UserEntity> _store(AuthSession session) async {
    await _storageManager.saveSession(
      accessToken: session.token,
      refreshToken: session.refreshToken,
      userId: session.user.id,
    );
    return _saveProfile(session.user);
  }

  Future<UserEntity> _saveProfile(UserModel user) async {
    await _storageManager.saveProfile(user.toJson());
    return user;
  }

  Future<ApiResult<T>> _guard<T>(
    Future<T> Function() call, {
    _Ctx context = _Ctx.other,
  }) async {
    try {
      return ApiResult.success(await call());
    } on AppException catch (e) {
      return ApiResult.error(mapAuthError(e, context));
    } catch (e) {
      return ApiResult.error(UnknownException(e.toString()));
    }
  }
}

/// Which screen asked: the same API code reads differently on each.
enum _Ctx { login, register, code, send, loginCode, reset, profile, other }

/// The API's error codes (`INVALID_CREDENTIALS`, `OTP_INVALID`...) as the
/// codes the auth screens branch on (`bad_credentials`, `bad_code`,
/// `no_account`), and the field errors the sign-up form shows. The
/// server's `message` (already in the member's language) is kept for
/// display.
AppException mapAuthError(AppException e, [Object? context]) {
  final code = e.errorCode;
  if (code == null) return e;
  final ctx = context is _Ctx ? context : _Ctx.other;
  ValidationException field(String name) => ValidationException(
    e.message,
    errorCode: code,
    fieldErrors: {
      name: [e.message],
    },
  );
  BadRequestException as(String mapped) =>
      BadRequestException(e.message, errorCode: mapped);
  return switch (code) {
    'EMAIL_ALREADY_EXISTS' when ctx == _Ctx.register => field('email'),
    'PHONE_ALREADY_EXISTS' when ctx == _Ctx.register => field('phone'),
    'WEAK_PASSWORD' when ctx == _Ctx.register => field('password'),
    'INVALID_CREDENTIALS' when ctx == _Ctx.register => field('email'),
    'VALIDATION_ERROR' when ctx == _Ctx.profile => field('name'),
    'INVALID_CREDENTIALS' when ctx == _Ctx.loginCode => as('no_account'),
    'INVALID_CREDENTIALS' => as('bad_credentials'),
    'OTP_INVALID' => as('bad_code'),
    'OTP_EXPIRED' => as('code_expired'),
    'TOO_MANY_ATTEMPTS' || 'TOO_MANY_REQUESTS' => as('too_many'),
    'ACCOUNT_SUSPENDED' ||
    'ACCOUNT_DEACTIVATED' ||
    'ACCOUNT_DELETED' ||
    'ACCOUNT_NOT_ACTIVE' => as('account_blocked'),
    _ => e,
  };
}
