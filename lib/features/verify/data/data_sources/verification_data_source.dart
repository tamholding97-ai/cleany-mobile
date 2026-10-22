import '../../../../../config/api_path.dart';
import '../../../../../core/service/local_data_manager.dart';
import '../../../../../core/service/webservice/dio_helper.dart';
import '../../../../../models/user_model.dart';

abstract class VerificationDataSource {
  Future<bool> verify(String code, {String? emailOrPhone});

  Future<bool> resend({String? emailOrPhone});

  Future<bool> send({String? emailOrPhone});
}

/// Data source for POST auth/send-otp + auth/check-otp (Cleany QA).
abstract class AuthVerifyOtpDataSource {
  /// Sends OTP; API expects `{ "email": "..." }`.
  Future<void> sendOtp(String email);

  /// Validates OTP via [check-otp], then returns session using [auth/me] + stored token.
  Future<UserAuthResponseModel> verify(String email, String otp);
}

class AuthVerifyOtpDataSourceImpl implements AuthVerifyOtpDataSource {
  final ApiService apiService;

  AuthVerifyOtpDataSourceImpl(this.apiService);

  @override
  Future<void> sendOtp(String email) async {
    await apiService.post<Map<String, dynamic>>(
      url: ApiPath.sendOtp,
      requestBody: {'email': email.trim()},
      returnDataOnly: false,
      skipAuth: true,
    );
  }

  @override
  Future<UserAuthResponseModel> verify(String email, String otp) async {
    final trimmedEmail = email.trim();
    final trimmedOtp = otp.trim();
    final res = await apiService.post<Map<String, dynamic>>(
      url: ApiPath.checkOtp,
      requestBody: {'email': trimmedEmail, 'otp': trimmedOtp},
      returnDataOnly: false,
      skipAuth: true,
    );
    final ok = res['status'] == true ||
        res['success'] == true ||
        res['data'] == true;
    if (!ok) {
      throw StateError(
        res['message']?.toString() ?? 'OTP verification failed.',
      );
    }
    final token = dataManager.getToken()?.trim();
    if (token == null || token.isEmpty) {
      throw StateError(
        'OTP verified but no access token is stored. Create account or log in again.',
      );
    }
    final profile = await apiService.get<Map<String, dynamic>>(
      url: ApiPath.profile,
      returnDataOnly: true,
    );
    final user = UserModel.fromJson(Map<String, dynamic>.from(profile));
    return UserAuthResponseModel(user: user, accessToken: token);
  }
}

class VerifiyDataSourceImpl implements VerificationDataSource {
  final ApiService apiService;

  VerifiyDataSourceImpl(this.apiService);

  @override
  Future<bool> verify(String code, {String? emailOrPhone}) async {
    final res = await apiService.post(
      url: ApiPath.verifyOtp,
      requestBody: {"code": code, "phone": emailOrPhone},
    );
    return res;
  }

  @override
  Future<bool> resend({String? emailOrPhone}) async {
    return send(emailOrPhone: emailOrPhone);
  }

  @override
  Future<bool> send({String? emailOrPhone}) async {
    final res = await apiService.post(url: ApiPath.resendOtp);
    return res;
  }
}

class CheckPhoneDataSourceImpl implements VerificationDataSource {
  final ApiService apiService;

  CheckPhoneDataSourceImpl(this.apiService);

  @override
  Future<bool> verify(String code, {String? emailOrPhone}) async {
    final res = await apiService.post(
      url: ApiPath.verifyOtp,
      requestBody: {"code": code, 'phone': emailOrPhone},
    );
    return res;
  }

  @override
  Future<bool> resend({String? emailOrPhone}) async {
    final res = await apiService.post(
      url: ApiPath.resendOtp,
      requestBody: {'phone': emailOrPhone},
      returnDataOnly: false,
    );
    return res["success"] as bool;
  }

  @override
  Future<bool> send({String? emailOrPhone}) async {
    final res = await apiService.post(
      url: ApiPath.resendOtp,
      requestBody: {'phone': emailOrPhone},
      returnDataOnly: false,
    );
    return res["success"] as bool;
  }
}
