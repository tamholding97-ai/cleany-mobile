import '../../../../core/network/api_result.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/sample/sample_support.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/entities/account_entities.dart';
import '../../domain/repositories/account_repository.dart';

/// Mirrors the prototype's `server/api.js` `account`: in memory, same rules
/// and error codes.
class SampleAccountRepository implements AccountRepository {
  SampleAccountRepository({
    DateTime Function()? clock,
    Future<void> Function()? delay,
    this._passwords,
  }) : _now = clock ?? DateTime.now,
       _delay = delay ?? sampleDelay;

  final DateTime Function() _now;
  final Future<void> Function() _delay;

  final SamplePasswords? _passwords;

  // `seed.js`: Noor's password, preferences and one device.
  String _ownPassword = 'cleany123';
  String get _password => _passwords?.currentPassword ?? _ownPassword;
  set _password(String value) {
    _ownPassword = value;
    _passwords?.currentPassword = value;
  }

  AccountData _data = const AccountData(
    devices: [
      AccountDevice(id: 'd1', name: 'iPhone', city: 'Doha', current: true),
    ],
  );

  Future<ApiResult<T>> _guard<T>(T Function() body) async {
    await _delay();
    try {
      return ApiResult.success(body());
    } on AppException catch (e) {
      return ApiResult.error(e);
    }
  }

  @override
  Future<ApiResult<AccountData>> me() => _guard(() => _data);

  @override
  Future<ApiResult<AccountData>> setPrefs(AccountPrefs prefs) =>
      _guard(() => _data = _data.copyWith(prefs: prefs));

  @override
  Future<ApiResult<void>> changePassword({
    required String current,
    required String next,
  }) => _guard(() {
    if (_password != current) throw sampleError('bad_password');
    if (next.length < 8) throw sampleValidation({'next': 'password'});
    _password = next;
  });

  @override
  Future<ApiResult<AccountData>> signOutOthers() => _guard(
    () => _data = _data.copyWith(
      devices: [
        for (final d in _data.devices)
          if (d.current) d,
      ],
    ),
  );

  @override
  Future<ApiResult<AccountData>> requestDeletion() =>
      _guard(() => _data = _data.copyWith(deletionRequestedAt: () => _now()));

  @override
  Future<ApiResult<AccountData>> cancelDeletion() =>
      _guard(() => _data = _data.copyWith(deletionRequestedAt: () => null));

  // The API's own flows: the sample keeps the prototype's (preferences,
  // a deletion request with 30 days to cancel, a mobile changed through
  // support), so these aren't offered with it.
  static ApiResult<T> _unsupported<T>() =>
      ApiResult.error(sampleError('unsupported'));

  @override
  Future<ApiResult<AccountData>> setSwitch(String key, bool enabled) async =>
      _unsupported();

  @override
  Future<ApiResult<void>> deleteAccount({
    String? password,
    String? reason,
  }) async => _unsupported();

  @override
  Future<ApiResult<ContactCodeSent>> requestContactChange({
    required bool email,
    required String value,
  }) async => _unsupported();

  @override
  Future<ApiResult<UserEntity>> confirmContactChange({
    required bool email,
    required String value,
    required String code,
  }) async => _unsupported();

  @override
  Future<ApiResult<ContactCodeSent>> resendEmailConfirmation() async =>
      _unsupported();

  @override
  Future<ApiResult<UserEntity>> confirmAccountEmail(String code) async =>
      _unsupported();
}
