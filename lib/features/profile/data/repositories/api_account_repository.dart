import '../../../../core/utils/qatar_phone.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/storage/storage_manager.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/entities/account_entities.dart';
import '../../domain/repositories/account_repository.dart';
import '../datasources/account_remote_data_source.dart';

/// The account against the Cleany API. What the prototype had and the API
/// doesn't (its fixed preference switches, signing out other devices, a
/// deletion request with 30 days to cancel) fails with `unsupported`; the
/// screens don't offer it in API mode.
class ApiAccountRepository implements AccountRepository {
  ApiAccountRepository(this._remote, this._storage);

  final AccountRemoteDataSource _remote;
  final StorageManager _storage;

  AccountData _data = const AccountData(switches: []);

  /// The API's codes in the ones the screens branch on.
  static AppException _translate(AppException e) {
    if (e.errorCode == 'WEAK_PASSWORD' || e.errorCode == 'PASSWORD_UNCHANGED') {
      return ValidationException(
        e.message,
        errorCode: 'password',
        fieldErrors: {
          'next': [e.message],
        },
      );
    }
    final code = switch (e.errorCode) {
      'CURRENT_PASSWORD_INCORRECT' => 'bad_password',
      'PASSWORD_REQUIRED' => 'password_required',
      'OTP_INVALID' => 'bad_code',
      'OTP_EXPIRED' => 'code_expired',
      'EMAIL_ALREADY_EXISTS' => 'email_taken',
      'PHONE_ALREADY_EXISTS' => 'phone_taken',
      'CONTACT_UNCHANGED' => 'unchanged',
      'EMAIL_ALREADY_CONFIRMED' => 'already_confirmed',
      'NO_EMAIL' => 'no_email',
      'TOO_MANY_ATTEMPTS' || 'TOO_MANY_REQUESTS' => 'too_many',
      _ => null,
    };
    // The server's own message, in the app's language, stays the text.
    return code == null ? e : BadRequestException(e.message, errorCode: code);
  }

  Future<ApiResult<T>> _guard<T>(Future<T> Function() call) async {
    try {
      return ApiResult.success(await call());
    } on AppException catch (e) {
      return ApiResult.error(_translate(e));
    } catch (e) {
      return ApiResult.error(UnknownException(e.toString()));
    }
  }

  static ApiResult<T> _unsupported<T>() => const ApiResult.error(
    BadRequestException('Something went wrong', errorCode: 'unsupported'),
  );

  /// The switches and the devices. The switches are the Notifications
  /// page's data: failing to load them (offline) fails the account, so the
  /// page shows the error with Retry rather than "nothing to switch off".
  /// A devices list that fails is left empty.
  @override
  Future<ApiResult<AccountData>> me() => _guard(() async {
    final devicesF = _remote.devices().catchError(
      (Object _) => const <AccountDevice>[],
    );
    final switches = await _remote.notificationSettings();
    final devices = await devicesF;
    return _data = AccountData(switches: switches, devices: devices);
  });

  @override
  Future<ApiResult<AccountData>> setPrefs(AccountPrefs prefs) async =>
      _unsupported();

  @override
  Future<ApiResult<AccountData>> setSwitch(String key, bool enabled) =>
      _guard(() async {
        final list = await _remote.setNotificationSetting(key, enabled);
        return _data = _data.copyWith(switches: list);
      });

  @override
  Future<ApiResult<void>> changePassword({
    required String current,
    required String next,
  }) => _guard(() => _remote.changePassword(current: current, next: next));

  @override
  Future<ApiResult<AccountData>> signOutOthers() async => _unsupported();

  @override
  Future<ApiResult<AccountData>> requestDeletion() async => _unsupported();

  @override
  Future<ApiResult<AccountData>> cancelDeletion() async => _unsupported();

  @override
  Future<ApiResult<void>> deleteAccount({String? password, String? reason}) =>
      _guard(() async {
        await _remote.deleteAccount(password: password, reason: reason);
        await _storage.clearSession();
      });

  @override
  Future<ApiResult<ContactCodeSent>> requestContactChange({
    required bool email,
    required String value,
  }) => _guard(
    () => _remote.requestContactChange(
      email: email,
      value: _contact(email, value),
    ),
  );

  @override
  Future<ApiResult<UserEntity>> confirmContactChange({
    required bool email,
    required String value,
    required String code,
  }) => _guard(() async {
    final user = await _remote.confirmContactChange(
      email: email,
      value: _contact(email, value),
      code: code.trim(),
    );
    await _storage.saveProfile(user.toJson());
    return user;
  });

  @override
  Future<ApiResult<ContactCodeSent>> resendEmailConfirmation() =>
      _guard(_remote.resendEmailConfirmation);

  @override
  Future<ApiResult<UserEntity>> confirmAccountEmail(String code) =>
      _guard(() async {
        final user = await _remote.confirmAccountEmail(code.trim());
        await _storage.saveProfile(user.toJson());
        return user;
      });
}

/// A Qatar mobile as the API takes it (`+974 5512 3456`), whatever the
/// member typed: `55123456`, `+97455123456`, Arabic digits.
String _contact(bool email, String value) =>
    email ? value.trim() : normQatarMobile(value) ?? value.trim();
