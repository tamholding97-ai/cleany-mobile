import '../../../../core/network/api_result.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/sample/sample_support.dart';
import '../../../../core/storage/storage_manager.dart';
import '../../../../core/utils/i18n.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/user_model.dart';

class _SampleUser {
  _SampleUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
    required this.verified,
  });

  final int id;
  String name;
  String email;
  String phone;
  String password;
  bool verified;

  UserEntity get entity => UserEntity(
    id: '$id',
    name: name,
    email: email,
    phone: phone,
    isEmailVerified: verified,
  );
}

class _Attempts {
  int n = 0;
  DateTime until = DateTime.fromMillisecondsSinceEpoch(0);
}

/// Mirrors the prototype's `server/api.js` `auth`: in memory, with its
/// checks, its error codes and its one-code-fits-all (`258025`). Signing in
/// accepts an email or a Qatar mobile number.
class SampleAuthRepository implements AuthRepository, SamplePasswords {
  SampleAuthRepository(this._storage, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  final StorageManager _storage;
  final DateTime Function() _now;

  static const _demoCode = '258025';
  static const _sampleToken = 'sample-session';

  final _users = <_SampleUser>[
    _SampleUser(
      id: 1,
      name: 'Noor Al-Mansouri',
      email: 'noor@example.com',
      phone: '+974 5512 3456',
      password: 'cleany123',
      verified: true,
    ),
  ];
  final _attempts = <String, _Attempts>{};
  int _nextId = 2;

  /// `normPhone`: +974 5512 3456, or null if it isn't a Qatar mobile.
  static String? normPhone(String input) {
    final d = latinDigits(input).replaceAll(RegExp(r'\D'), '');
    final local = d.startsWith('974') && d.length == 11 ? d.substring(3) : d;
    if (local.length == 8 && RegExp('^[3567]').hasMatch(local)) {
      return formatPhone(local);
    }
    return null;
  }

  static bool _validEmail(String e) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$').hasMatch(e.trim());

  _SampleUser? _find(String identifier) {
    final id = identifier.trim();
    if (id.contains('@')) {
      final e = id.toLowerCase();
      for (final u in _users) {
        if (u.email.toLowerCase() == e) return u;
      }
      return null;
    }
    final ph = normPhone(id);
    for (final u in _users) {
      if (u.phone == ph) return u;
    }
    return null;
  }

  void _throttle(String key) {
    final a = _attempts[key];
    if (a != null && a.until.isAfter(_now())) {
      throw sampleError('too_many', {
        's': a.until.difference(_now()).inSeconds + 1,
      });
    }
  }

  void _failAttempt(String key) {
    final a = _attempts.putIfAbsent(key, _Attempts.new);
    a.n += 1;
    if (a.n >= 5) {
      a.n = 0;
      a.until = _now().add(const Duration(seconds: 30));
    }
  }

  Map<String, dynamic> _json(UserEntity u) => UserModel(
    id: u.id,
    name: u.name,
    email: u.email,
    phone: u.phone,
    isEmailVerified: u.isEmailVerified,
  ).toJson();

  // Reopening the app keeps the session but not this: the sample customer.
  _SampleUser get _signedIn => _active ?? _users.first;
  _SampleUser? _active;

  @override
  String get currentPassword => _signedIn.password;

  @override
  set currentPassword(String value) => _signedIn.password = value;

  Future<UserEntity> _start(_SampleUser u) async {
    _active = u;
    await _storage.saveSession(accessToken: _sampleToken, userId: '${u.id}');
    await _storage.saveProfile(_json(u.entity));
    return u.entity;
  }

  Future<ApiResult<T>> _guard<T>(Future<T> Function() body) async {
    await sampleDelay();
    try {
      return ApiResult.success(await body());
    } on AppException catch (e) {
      return ApiResult.error(e);
    }
  }

  @override
  bool get sendsCodesBySms => true;

  /// One count per account, so switching between the email and the mobile
  /// doesn't get around the lock; an unknown one counts on its own.
  @override
  Future<ApiResult<UserEntity>> login({
    required String identifier,
    required String password,
  }) => _guard(() async {
    final id = identifier.trim();
    final u = _find(id);
    final key = 'login:${u?.id ?? normPhone(id) ?? id.toLowerCase()}';
    _throttle(key);
    if (u == null || u.password != password) {
      _failAttempt(key);
      throw sampleError('bad_credentials');
    }
    if (!u.verified) throw sampleError('not_verified');
    return _start(u);
  });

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
    final errors = <String, String>{};
    if (name.trim().length < 2) errors['name'] = 'name';
    final ph = normPhone(phone);
    if (ph == null) errors['phone'] = 'phone';
    if (!_validEmail(email)) errors['email'] = 'email';
    if (password.length < 8) errors['password'] = 'password';
    if (ph != null && _users.any((u) => u.phone == ph)) {
      errors['phone'] = 'phone_taken';
    }
    if (_validEmail(email) && _find(email) != null) {
      errors['email'] = 'email_taken';
    }
    if (errors.isNotEmpty) throw sampleValidation(errors);
    final u = _SampleUser(
      id: _nextId++,
      name: name.trim(),
      email: email.trim(),
      phone: ph!,
      password: password,
      verified: false,
    );
    _users.add(u);
    return u.entity;
  });

  /// [identifier] is whichever the code went to: the email or the mobile.
  @override
  Future<ApiResult<UserEntity>> verifyEmail({
    required String identifier,
    required String otp,
  }) => _guard(() async {
    final u = _find(identifier);
    if (u == null) throw sampleError('not_found');
    final key = 'otp:${u.id}';
    _throttle(key);
    if (otp.trim() != _demoCode) {
      _failAttempt(key);
      throw sampleError('bad_code');
    }
    u.verified = true;
    return _start(u);
  });

  void _checkIdentifier(String id) {
    if (id.contains('@')) {
      if (!_validEmail(id)) throw sampleValidation({'email': 'email'});
    } else if (normPhone(id) == null) {
      throw sampleValidation({'phone': 'phone'});
    }
  }

  /// A new sign-up code, or the password reset's: same answer whether or
  /// not the account exists, as the prototype's `requestReset`.
  @override
  Future<ApiResult<void>> sendOtp({required String identifier}) =>
      _guard(() async => _checkIdentifier(identifier.trim()));

  /// The prototype's `requestLoginCode`.
  @override
  Future<ApiResult<void>> requestLoginCode({required String identifier}) =>
      _guard(() async {
        final id = identifier.trim();
        _checkIdentifier(id);
        if (_find(id) == null) throw sampleError('no_account');
      });

  @override
  Future<ApiResult<UserEntity>> resetPassword({
    required String identifier,
    required String otp,
    required String password,
  }) => _guard(() async {
    final u = _find(identifier);
    if (u == null || otp.trim() != _demoCode) throw sampleError('bad_code');
    if (password.length < 8) throw sampleValidation({'password': 'password'});
    u
      ..password = password
      ..verified = true;
    return _start(u);
  });

  @override
  Future<ApiResult<UserEntity>> getCurrentUser() => _guard(() async {
    final json = await _storage.readProfile();
    if (json == null) throw const UnauthorizedException();
    return UserModel.fromJson(json);
  });

  @override
  Future<ApiResult<UserEntity>> updateAccount({
    required String name,
    required String email,
    required String phone,
    String? password,
    String? profilePhotoPath,
  }) => _guard(() async {
    final json = await _storage.readProfile();
    if (json == null) throw const UnauthorizedException();
    final current = UserModel.fromJson(json);
    final errors = <String, String>{};
    if (name.trim().length < 2) errors['name'] = 'name';
    final ph = phone.trim().isEmpty ? null : normPhone(phone);
    if (phone.trim().isNotEmpty && ph == null) errors['phone'] = 'phone';
    if (!_validEmail(email)) errors['email'] = 'email';
    if (errors.isNotEmpty) throw sampleValidation(errors);
    final user = UserEntity(
      id: current.id,
      name: name.trim(),
      email: email.trim(),
      phone: ph ?? current.phone,
      isEmailVerified: current.isEmailVerified,
    );
    await _storage.saveProfile(_json(user));
    return user;
  });

  @override
  Future<ApiResult<void>> updateFcmToken(String fcmToken) async =>
      const ApiResult.success(null);

  @override
  Future<void> logout() async {
    await sampleDelay();
    await _storage.clearSession();
  }

  @override
  Future<ApiResult<void>> deleteAccount() => _guard(() async {
    await _storage.clearSession();
  });
}
