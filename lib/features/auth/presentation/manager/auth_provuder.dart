import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:Cleany/core/service/webservice/dio_helper.dart';
import 'package:Cleany/models/user_model.dart';
import '../../../../../core/service/auth_service.dart';
import '../../../../../core/service/local_data_manager.dart';
import '../../../../../main.dart';
import '../../../verify/data/data_sources/verification_data_source.dart';
import '../../../verify/data/repositories/auth_verify_otp_repo_impl.dart';
import '../../../verify/data/repositories/verify_repo_impl.dart';
import '../../../verify/presentation/pages/verify_view.dart';
import '../../../root/view/root_view.dart';
import '../../domain/entities/create_account_params.dart';
import '../../domain/use_cases/create_account_use_case.dart';
import '../../domain/use_cases/login_user_use_case.dart';
import '../../domain/use_cases/register_user_use_case.dart';

final authNotifierProvider =
    StateNotifierProvider.autoDispose<AuthNotifier, bool>((ref) {
  return AuthNotifier(ref);
});

/// Obscure text for password fields on login / register.
final securePasswordProvider =
    StateProvider.family.autoDispose<bool, dynamic>((ref, _) => true);

final isLoadingProvider = StateProvider.autoDispose<bool>((ref) => false);

class AuthNotifier extends StateNotifier<bool> {
  AuthNotifier(this.ref) : super(false);
  Ref ref;

  /// After OTP is confirmed, persist [access_token] + [user] and open home.
  Future<void> applyVerifiedSession(UserAuthResponseModel auth) async {
    final user = auth.user;
    final token = auth.accessToken?.trim();
    if (user == null || token == null || token.isEmpty) {
      throw StateError(
        'OTP verified but session is missing. Expected access_token and user after verification.',
      );
    }
    await dataManager.setGuestMode(false);
    final idStr = user.id?.toString();
    if (idStr != null && idStr.isNotEmpty) {
      await dataManager.setId(idStr);
    }
    await dataManager.setToken(token);
    await dataManager.setUser(user);
    await dataManager.setUserRole(user.role ?? 'STUDENT');
    ref.read(userProvider.notifier).state = user;
    Get.offAll(() => const RootView());
  }

  Future<void> _persistAuthSession({
    required String token,
    required UserModel userModel,
  }) async {
    await dataManager.setGuestMode(false);
    final idStr = userModel.id?.toString();
    if (idStr != null && idStr.isNotEmpty) {
      await dataManager.setId(idStr);
    }
    await dataManager.setToken(token);
    await dataManager.setUser(userModel);
    await dataManager.setUserRole(userModel.role ?? 'STUDENT');
    ref.read(userProvider.notifier).state = userModel;
  }

  Future login(Map<String, dynamic> data) async {
    state = true;
    try {
      final res = await getIt<LoginUserUseCase>().call(data);
      res.fold((l) {
        throw l;
      }, (r) async {
        await handleUser(r, null, data);
      });
    } finally {
      state = false;
    }
  }

  Future register(Map<String, dynamic> data) async {
    state = true;
    try {
      final res = await getIt<RegisterUserUseCase>().call(data);
      res.fold((l) {
        throw l;
      }, (r) async {
        await handleUser(r, null, data, checkIsVerified: true);
      });
    } finally {
      state = false;
    }
  }

  Future<void> createAccount(CreateAccountParams params) async {
    state = true;
    try {
      final res = await getIt<CreateAccountUseCase>().call(params);
      res.fold((l) {
        throw l;
      }, (r) async {
        await handleUser(
          r,
          null,
          {
            'email': params.email,
            'phone': params.phone,
          },
          checkIsVerified: true,
          skipOtpAfterRegistration: false,
        );
      });
    } finally {
      state = false;
    }
  }

  Future<void> handleUser(UserAuthResponseModel? user,
      PreAuthResponseModel? preAuth, Map<String, dynamic> data,
      {bool checkIsVerified = false,
      bool skipOtpAfterRegistration = false}) async {
    if (preAuth != null) {
      final sendTo = data["phone"]?.toString() ??
          data["email"]?.toString() ??
          '';
      showModalBottomSheet(
        context: Get.context!,
        builder: (context) {
          return VerifyView(
            repo: VerifyRepoImpl(
              dataSource: VerifiyDataSourceImpl(getIt<ApiService>()),
              sendTo: sendTo,
            ),
          );
        },
      );
    }
    if (user != null) {
      final userData = user;

      if (userData.accessToken != null && userData.user != null) {
        // Some backends return a token even when the account still requires OTP.
        // In that case, force the OTP flow instead of entering the app.
        if (checkIsVerified == true &&
            userData.user!.emailVerifiedAt == null &&
            userData.user!.id != null) {
          final sendTo = userData.user!.email ??
              data['email']?.toString() ??
              data['phone']?.toString() ??
              '';
          final userId = userData.user!.id!;
          if (sendTo.isNotEmpty) {
            // [auth/check-otp] + [auth/me] need a stored Bearer token.
            await _persistAuthSession(
              token: userData.accessToken!,
              userModel: userData.user!,
            );
            return Get.to(
              () => VerifyView(
                repo: AuthVerifyOtpRepoImpl(
                  dataSource: AuthVerifyOtpDataSourceImpl(getIt<ApiService>()),
                  sendTo: sendTo,
                  userId: userId.toString(),
                ),
              ),
            );
          }
        }
        await _persistAuthSession(
          token: userData.accessToken!,
          userModel: userData.user!,
        );

        return Get.offAll(() => const RootView());
      }

      // Register / create-account: no token yet — OTP unless [skipOtpAfterRegistration].
      if (userData.user != null && userData.accessToken == null) {
        if (skipOtpAfterRegistration) {
          await dataManager.setGuestMode(false);
          final um = userData.user!;
          final idStr = um.id?.toString();
          if (idStr != null && idStr.isNotEmpty) {
            await dataManager.setId(idStr);
          }
          await dataManager.setUser(um);
          await dataManager.setUserRole(um.role ?? 'STUDENT');
          ref.read(userProvider.notifier).state = um;
          return Get.offAll(() => const RootView());
        }
        final sendTo = userData.user!.email ??
            data['email']?.toString() ??
            data['phone']?.toString() ??
            '';
        final userId = userData.user!.id;
        if (sendTo.isNotEmpty && userId != null) {
          // After registration, open OTP screen and trigger POST auth/send-otp.
          // (VerifyNotifier auto-calls repo.send() for AuthVerifyOtpRepoImpl.)
          Get.to(
            () => VerifyView(
              repo: AuthVerifyOtpRepoImpl(
                dataSource: AuthVerifyOtpDataSourceImpl(getIt<ApiService>()),
                sendTo: sendTo,
                userId: userId.toString(),
              ),
            ),
          );
        }
      }
    }
  }
}

final fingerprintControllerProvider = StateProvider.autoDispose<bool>((ref) {
  return dataManager.getFingerprintEnabled();
});
