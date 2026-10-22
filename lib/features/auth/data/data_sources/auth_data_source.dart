import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:Cleany/core/service/local_data_manager.dart';
import 'package:path/path.dart' as p;

import '../../../../../config/api_path.dart';
import '../../../../../core/service/webservice/dio_helper.dart';
import '../../../../../models/user_model.dart';
import '../../domain/entities/create_account_params.dart';
import '../../domain/entities/password_reset_entities.dart';
import '../../domain/entities/update_account_params.dart';

abstract class AuthDataSource {
  Future<UserAuthResponseModel> login(Map<String, dynamic> data);

  Future<UserAuthResponseModel> register(Map<String, dynamic> data);

  Future<UserAuthResponseModel> createAccount(CreateAccountParams params);

  Future<UserModel> getMyProfile();

  Future<UserModel> updateAccount(UpdateAccountParams params);

  Future<bool> logOut();

  Future<bool> deleteAccount();

  Future<bool> updateFcmToken(String fcmToken);

  /// Public endpoint: sends OTP to [email] (`application/x-www-form-urlencoded`).
  Future<PasswordResetOtpResult> sendPasswordResetOtp(String email);

  /// Public endpoint: sets new password using [email], [otp], [password].
  Future<void> resetPassword(ResetPasswordParams params);
}

class AuthDataSourceImpl extends AuthDataSource {
  AuthDataSourceImpl(this.apiService);

  final ApiService apiService;

  /// API requires [fcm_token]; refresh from Firebase when not cached.
  Future<String> _resolveFcmToken() async {
    var t = dataManager.getFCMToken()?.trim();
    if (t != null && t.isNotEmpty) return t;
    try {
      final fresh = await FirebaseMessaging.instance.getToken();
      if (fresh != null && fresh.trim().isNotEmpty) {
        await dataManager.setFCMToken(fresh);
        return fresh;
      }
    } catch (_) {}
    // Non-empty placeholder so Laravel `required` passes; update token later if needed.
    return 'pending';
  }

  UserAuthResponseModel _userAuthFromWrappedResponse(Map<String, dynamic> raw) {
    final Map<String, dynamic> payload = raw['data'] is Map
        ? Map<String, dynamic>.from(raw['data'] as Map)
        : raw;
    final userRaw = payload['user'];
    if (userRaw is Map) {
      final token = payload['access_token'] ??
          payload['token'] ??
          payload['accessToken'];
      return UserAuthResponseModel.fromJson({
        'user': Map<String, dynamic>.from(userRaw),
        'access_token': token,
        'token_type': payload['token_type'],
      });
    }
    throw StateError(
      'Create-account response missing user. Keys: ${payload.keys.toList()}',
    );
  }

  @override
  Future<UserAuthResponseModel> login(Map<String, dynamic> data) async {
    final res = await apiService.post(
      url: ApiPath.login,
      requestBody: data,
      returnDataOnly: false,
    );

    final raw = Map<String, dynamic>.from(res as Map);
    // Laravel often wraps as { success, data: { user, access_token } }; some APIs return user + token at root.
    final Map<String, dynamic> payload = raw['data'] is Map
        ? Map<String, dynamic>.from(raw['data'] as Map)
        : raw;

    final token = payload['access_token'] ?? payload['token'];
    final userRaw = payload['user'];
    if (token == null || userRaw is! Map) {
      throw StateError(
        'Login response missing access_token/token or user map. Keys: ${payload.keys.toList()}',
      );
    }

    final userMap = Map<String, dynamic>.from(userRaw);

    await dataManager.deleteToken();
    await dataManager.setToken(token.toString());
    await dataManager.setId(userMap['id'].toString());

    final user = UserModel.fromJson(userMap);
    await dataManager.setUser(user);

    return UserAuthResponseModel.fromJson({
      'user': userMap,
      'access_token': token.toString(),
      'token_type': payload['token_type'],
    });
  }

  @override
  Future<UserAuthResponseModel> register(Map<String, dynamic> data) async {
    final res = await apiService.post<Map<String, dynamic>>(
      url: ApiPath.register,
      requestBody: data,
      returnDataOnly: false,
    );
    return UserAuthResponseModel.fromJson(Map<String, dynamic>.from(res));
  }

  @override
  Future<UserAuthResponseModel> createAccount(CreateAccountParams params) async {
    final map = <String, dynamic>{
      'name': params.name,
      'email': params.email,
      'password': params.password,
      'phone': params.phone,
      'fcm_token': await _resolveFcmToken(),
    };
    final path = params.profilePhotoPath?.trim();
    if (path != null && path.isNotEmpty) {
      map['profile_photo'] = await MultipartFile.fromFile(
        path,
        filename: p.basename(path),
      );
    }
    final form = FormData.fromMap(map);
    final res = await apiService.post<Map<String, dynamic>>(
      url: ApiPath.createAccount,
      requestBody: form,
      returnDataOnly: false,
      skipAuth: true,
    );
    return _userAuthFromWrappedResponse(Map<String, dynamic>.from(res));
  }

  @override
  Future<UserModel> getMyProfile() async {
    final response = await apiService.get(
      url: ApiPath.profile,
      returnDataOnly: true,
    );
    return UserModel.fromJson(response);
  }

  UserModel _userFromUpdateResponse(Map<String, dynamic> raw) {
    final Map<String, dynamic> payload = raw['data'] is Map
        ? Map<String, dynamic>.from(raw['data'] as Map)
        : raw;
    final userRaw = payload['user'];
    if (userRaw is Map) {
      return UserModel.fromJson(Map<String, dynamic>.from(userRaw));
    }
    if (payload['id'] != null) {
      return UserModel.fromJson(payload);
    }
    throw StateError(
      'Update account: missing user in response. Keys: ${payload.keys.toList()}',
    );
  }

  @override
  Future<UserModel> updateAccount(UpdateAccountParams params) async {
    final fields = <String, dynamic>{
      'name': params.name.trim(),
      'email': params.email.trim(),
      'phone': params.phone.trim(),
    };
    final pwd = params.password?.trim();
    if (pwd != null && pwd.isNotEmpty) {
      fields['password'] = pwd;
    }
    final photoPath = params.profilePhotoPath?.trim();
    if (photoPath != null && photoPath.isNotEmpty) {
      fields['profile_photo'] = await MultipartFile.fromFile(
        photoPath,
        filename: p.basename(photoPath),
      );
    }
    final form = FormData.fromMap(fields);
    final res = await apiService.post<Map<String, dynamic>>(
      url: ApiPath.updateAccount,
      requestBody: form,
      returnDataOnly: false,
    );
    final user = _userFromUpdateResponse(Map<String, dynamic>.from(res));
    await dataManager.setUser(user);
    return user;
  }

  @override
  Future<bool> logOut() async {
    await apiService.post(url: ApiPath.logout);
    return true;
  }

  @override
  Future<bool> deleteAccount() async {
    await apiService.post(
      url: ApiPath.deleteAccount,
      requestBody: <String, dynamic>{},
    );
    return true;
  }

  @override
  Future<bool> updateFcmToken(String fcmToken) async {
    await apiService.post(
      url: ApiPath.updateFcmToken,
      requestBody: <String, dynamic>{'fcm_token': fcmToken},
    );
    return true;
  }

  static const _formHeaders = <String, dynamic>{
    Headers.contentTypeHeader: Headers.formUrlEncodedContentType,
  };

  bool _isTruthyStatus(Map<String, dynamic> map) {
    final s = map['status'];
    if (s is bool) return s;
    if (s is num) return s != 0;
    if (s is String) {
      final t = s.toLowerCase();
      return t == 'true' || t == '1' || t == 'success';
    }
    final ok = map['success'];
    if (ok is bool) return ok;
    return false;
  }

  @override
  Future<PasswordResetOtpResult> sendPasswordResetOtp(String email) async {
    final res = await apiService.post<Map<String, dynamic>>(
      url: ApiPath.sendOtp,
      requestBody: <String, dynamic>{'email': email.trim()},
      returnDataOnly: false,
      skipAuth: true,
      additionalHeaders: _formHeaders,
    );
    final raw = Map<String, dynamic>.from(res);
    if (!_isTruthyStatus(raw)) {
      final msg = raw['message']?.toString().trim();
      throw StateError(
        (msg != null && msg.isNotEmpty)
            ? msg
            : 'Could not send verification code. Please try again.',
      );
    }
    return PasswordResetOtpResult(
      message: raw['message']?.toString().trim().isNotEmpty == true
          ? raw['message'].toString().trim()
          : 'OTP sent successfully.',
    );
  }

  @override
  Future<void> resetPassword(ResetPasswordParams params) async {
    final res = await apiService.post<Map<String, dynamic>>(
      url: ApiPath.resetPassword,
      requestBody: <String, dynamic>{
        'email': params.email.trim(),
        'password': params.password,
        'otp': params.otp.trim(),
      },
      returnDataOnly: false,
      skipAuth: true,
      additionalHeaders: _formHeaders,
    );
    final raw = Map<String, dynamic>.from(res);
    if (!_isTruthyStatus(raw)) {
      final msg = raw['message']?.toString().trim();
      throw StateError(
        (msg != null && msg.isNotEmpty)
            ? msg
            : 'Could not reset password. Please try again.',
      );
    }
  }
}
