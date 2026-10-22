import 'package:Cleany/features/auth/presentation/manager/auth_provuder.dart';
import 'package:Cleany/ui/shared_widgets/scaffold_back_ground.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import '../../../../../config/app_font.dart';
import '../../../../../helper/responsive.dart';
import '../../../../../ui/shared_widgets/custom_filled_button.dart';
import '../../../../../ui/shared_widgets/custom_otp.dart';
import '../../../../../ui/shared_widgets/custom_outlined_button.dart';
import '../../../../../ui/ui.dart';
import '../../../auth/presentation/view/login_page.dart';
import '../../domain/repositories/verification_repo.dart';
import '../manager/verify_provider.dart';

final codeProvider = StateProvider.autoDispose<String?>((ref) {
  return null;
});

class VerifyView extends ConsumerWidget {
  const VerifyView({
    required this.repo,
    this.isLogin = false,
    super.key,
  });

  final VerificationRepo repo;
  final bool isLogin;

  @override
  Widget build(BuildContext context, ref) {
    responsiveInit(context);
    final stateProvider = ref.watch(verifyProvider(repo));
    final authProvider = ref.watch(authNotifierProvider.notifier);
    final notifier = ref.watch(verifyProvider(repo).notifier);
    ref.listen(verifyProvider(repo), (previous, next) async {
      if (next is ErrorState) {
        UIHelper.showSnackBar(next.message, context);
      } else if (next is CloseState || next is RegisterComplete) {
        if (next is CloseState && next.isSuccess == false) {
          UIHelper.showSnackBar(next.message ?? '', context);
          return;
        }
        if (repo.userId != null) {
          Get.back();
          final pending = repo.pendingVerifiedAuth;
          final token = pending?.accessToken?.trim();
          if (pending != null &&
              token != null &&
              token.isNotEmpty &&
              pending.user != null) {
            try {
              await ref
                  .read(authNotifierProvider.notifier)
                  .applyVerifiedSession(pending);
            } catch (e) {
              if (context.mounted) {
                UIHelper.showSnackBar(e.toString(), context);
              }
              Get.offAll(() => const LoginPage());
            }
            return;
          }
          final message = (next is CloseState ? next.message : null) ??
              "OTP verified successfully".tr;
          UIHelper.showSnackBar(message, context);
          Get.offAll(() => const LoginPage());
        }
      }
    });
    return ScaffoldBackGround(
        title: "Check phone number".tr,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(vertical: 20.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Gap(40.h),
                    Text(
                      "Verification code".tr,
                      style: AppFont.font18W700NearlyWhite.copyWith(color: Colors.black),
                    ),
                    Gap(20.h),
                    Row(
                      children: [
                        Flexible(
                          child: RichText(
                              text: TextSpan(children: [
                                TextSpan(
                                    text: "we will send you otp message".tr,
                                    style: AppFont.font14W500White.copyWith(color: Colors.black)),
                                TextSpan(
                                    text: "",
                                    style: AppFont.font12W600White.copyWith(color: Colors.black)),
                                TextSpan(
                                    text: "(${repo.sendTo})",
                                    style: AppFont.font14W700White.copyWith(color: Colors.black)),
                              ])),
                        ),
                      ],
                    ),
                    Gap(60.h),
                    CustomOTP(
                        controller: notifier.textController,
                        onChanged: (val) {
                          ref.read(codeProvider.notifier).state = val;
                        }),
                  ],
                ),
              ),
              Gap(24.h),
              Consumer(
                builder: (context, ref, child) {
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 26.w),
                    child: CustomFilledButton(
                      text: "Verify".tr,
                      isLoading: ref.watch(authNotifierProvider) || stateProvider is LoadingState &&
                          stateProvider.key == "verify",
                      ignorePressOnNotValid: true,
                      onPressed: () async {
                        final code = ref.read(codeProvider);
                        if (code == null || code.length != 6) return;
                        if (repo.userId != null) {
                          await notifier.verify(code);
                        } else if (isLogin) {
                          authProvider.login({
                            "code": code,
                            "phone": repo.sendTo
                          });
                        } else {
                          authProvider.register({
                            "code": code,
                            "phone": repo.sendTo
                          });
                        }
                      },
                      isValid: ref.watch(codeProvider)?.length == 6,
                    ),
                  );
                },
              ),
              if (stateProvider is! LoadingState) ...[
                Gap(16.h),
                StreamBuilder(
                  stream: notifier.stopWatch.rawTime,
                  builder: (context, snapshot) {
                    final isLoading = notifier.stopWatch.isRunning;

                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: 26.w),
                      child: CustomOutlinedButton(
                        text: isLoading
                            ? "${notifier.stopWatch.secondTime.value}"
                            : "Resend".tr,
                        isLoading: stateProvider is LoadingState &&
                            stateProvider.key == "verify",
                        ignorePressOnNotValid: true,
                        onPressed: () {
                          notifier.resend();
                        },
                        isValid: !isLoading,
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ));
  }
}
