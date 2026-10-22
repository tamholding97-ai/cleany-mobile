import 'package:Cleany/features/auth/presentation/view/forgot_password_email_page.dart';
import 'package:Cleany/features/auth/presentation/view/register_page.dart';
import 'package:Cleany/helper/responsive.dart';
import 'package:Cleany/ui/shared_widgets/scaffold_back_ground.dart';
import 'package:Cleany/ui/ui.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:Cleany/core/service/auth_service.dart';
import 'package:Cleany/core/service/local_data_manager.dart';
import 'package:Cleany/features/root/view/root_view.dart';
import 'package:Cleany/main.dart';
import 'package:Cleany/ui/shared_widgets/custom_filled_button.dart';
import 'package:Cleany/ui/shared_widgets/custom_text_field.dart';
import 'package:local_auth/local_auth.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../../../../../config/app_font.dart';
import '../../../../../ui/shared_widgets/custom_reactive_form_consumer.dart';
import '../../../../ui/shared_widgets/toggle_show_password_icon.dart';
import '../manager/auth_provuder.dart';

final isRememberProvider = StateProvider.autoDispose<bool>((ref) => false);

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  late final FormGroup formGroup;
  final FocusNode emailNode = FocusNode();
  final FocusNode passwordNode = FocusNode();

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (dataManager.getFingerprintEnabled() &&
          ref.read(userProvider)?.id != null) {
        _localAuth();
      }
    });
    formGroup = FormGroup({
      'email': FormControl<String>(
        validators: [Validators.required, Validators.email],
        value: '',
      ),
      'password': FormControl(
          validators: [Validators.required, Validators.minLength(6)],
          value: ""),
    });

    super.initState();
  }

  Future<void> _localAuth() async {
    final local = getIt<LocalAuthentication>();
    if (await local.authenticate(localizedReason: "Authenticate To Login".tr)) {
      Get.offAll(() => const RootView());
    }
  }

  Future<void> _submitLogin() async {
    if (formGroup.valid) {
      try {
        await ref.read(authNotifierProvider.notifier).login({
          ...formGroup.value,
        });
      } catch (e) {
        UIHelper.showAlert(e.toString(), type: DialogType.error);
      }
    } else {
      formGroup.markAllAsTouched();
    }
  }

  @override
  void dispose() {
    super.dispose();
    formGroup.dispose();
    passwordNode.dispose();
    emailNode.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldBackGround(
      title: "".tr,
      isRoot: true,
      child: ReactiveForm(
          formGroup: formGroup,
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 150,
                    decoration: BoxDecoration(
                         color: Colors.grey.shade200,                  
                          borderRadius: BorderRadius.circular(8),
                    ),
               
                    child:  Center(
                    child: TextButton(
                      onPressed: () async {
                        await dataManager.setGuestMode(true);
                        await dataManager.deleteToken();
                        await dataManager.deleteUser();
                        ref.read(userProvider.notifier).state = null;
                        Get.offAll(() => const RootView());
                      },
                      child: Text(
                        'Continue as guest'.tr,
                        style: AppFont.font14W600Primary.copyWith(
                          color: AppColor.backGroundColor,
                        ),
                      ),
                    ),
                  ),
                  ),
                  Image.asset(
                   'assets/base/logo-removebg-preview.png',
                    height: 200,
                    width: double.infinity,
                    color: AppColor.backGroundColor
                    ,
                  ),
                  Gap(40.h),
                  Text("Welcome Back".tr,
                      style: AppFont.font20W600White.copyWith(color: Colors.black),
                      textAlign: TextAlign.start),
                  
                  Gap(20),
                  CustomTextField(
                    formControlName: 'email',
                    hintText: 'Your email'.tr,
                    focusNode: emailNode,
                    inputType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    inputFormatter: [
                      FilteringTextInputFormatter.deny(RegExp(r'\s')),
                    ],
                    iconDataPrefix: Icon(
                      Icons.email_outlined,
                      color: Colors.grey,
                    ),
                  ),
                  Gap(12.h),
                  CustomTextField(
                    formControlName: "password",
                    hintText: "Your Password".tr,
                    focusNode: passwordNode,
                    textInputAction: TextInputAction.done,
                    onSubmittedAction: () {
                      _submitLogin();
                    },
                    iconDataPrefix: Icon(
                      Icons.lock,
                      color: Colors.grey,
                    ),
                    iconButton: ToggleShowPasswordButton(
                      onTap: () {
                        ref
                                .read(securePasswordProvider("password").notifier)
                                .state =
                            !ref.read(securePasswordProvider("password"));
                      },
                      showPass: ref.watch(securePasswordProvider("password")),
                    ),
                    obscure: ref.watch(securePasswordProvider("password")),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton(
                        onPressed: () =>
                            Get.to(() => const ForgotPasswordEmailPage()),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Forgot password?'.tr,
                          textAlign: TextAlign.start,
                          style: AppFont.font14W600Primary.copyWith(
                            color: AppColor.backGroundColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      InkWell(
                        onTap: () {
                          ref.read(isRememberProvider.notifier).state =
                              !ref.watch(isRememberProvider);
                        },
                        child: Row(
                          children: [
                            Icon(
                              ref.watch(isRememberProvider)
                                  ? Icons.check_circle
                                  : Icons.check_circle_outline,
                              color: AppColor.white,
                            ),
                            Gap(4),
                            Text(
                              "Remember me".tr,
                              style: AppFont.font14W500White,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Gap(24.h),
                  CustomReactiveFormValidationConsumer(
                      formGroup: formGroup,
                      builder: (context, _, child) {
                        return Consumer(builder: (context, ref, child) {
                          final isLoading = ref.watch(authNotifierProvider);
                          return CustomFilledButton(
                              isLoading: isLoading,
                              isValid: formGroup.valid,
                              color: Colors.black,
                              text: "Login".tr,                      
                              textSize: 20,
                              onPressed: () async {
                                await _submitLogin();
                              });
                        });
                      }),
                  Gap(24.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Don't have an account? ".tr,
                          style: AppFont.font14W500White.copyWith(color: Colors.black)),
                      InkWell(
                        onTap: () => Get.offAll(() => const RegisterPage()),
                        child: Text("Create account".tr,
                            style: AppFont.font14W600Primary.copyWith(color: AppColor.backGroundColor)),
                      ),
                    ],
                  ),
                  Gap(20.h),
                 
                  Gap(16.h),
                  // Row(
                  //   children: [
                  //     Expanded(
                  //         child: Divider(
                  //       color: AppColor.primary,
                  //     )),
                  //     Padding(
                  //       padding: const EdgeInsets.symmetric(horizontal: 12),
                  //       child: Text(
                  //         "Or".tr,
                  //         style: AppFont.font14W500White,
                  //       ),
                  //     ),
                  //     Expanded(
                  //         child: Divider(
                  //       color: AppColor.primary,
                  //     )),
                  //   ],
                  // ),
                  // Gap(16.h),
                  // Row(
                  //   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  //   children: [
                  //     ContainerButton(
                  //       radius: 25,
                  //       size: 50,
                  //       color: AppColor.primary,
                  //       widget: Padding(
                  //         padding: const EdgeInsets.all(8.0),
                  //         child: Image.asset(Assets.socialMedia.facebook.path),
                  //       ),
                  //     ),
                  //     ContainerButton(
                  //       radius: 25,
                  //       size: 50,
                  //       color: AppColor.primary,
                  //       widget: Padding(
                  //         padding: const EdgeInsets.all(8.0),
                  //         child: Image.asset(Assets.socialMedia.twitter.path),
                  //       ),
                  //     ),
                  //     ContainerButton(
                  //       radius: 25,
                  //       size: 50,
                  //       color: AppColor.primary,
                  //       widget: Padding(
                  //         padding: const EdgeInsets.all(8.0),
                  //         child: Image.asset(Assets.socialMedia.gmail.path),
                  //       ),
                  //     ),
                  //     if (Platform.isIOS)
                  //       ContainerButton(
                  //         radius: 25,
                  //         size: 50,
                  //         widget: Icon(Icons.apple, size: 35),
                  //       ),
                  //   ],
                  // ),
                  // if (dataManager.getFingerprintEnabled() &&
                  //     ref.watch(userProvider)?.id != null) ...[
                  //   Row(
                  //     children: [
                  //       const Expanded(
                  //           child: Divider(
                  //         thickness: 1,
                  //         color: Colors.grey,
                  //       )),
                  //       Padding(
                  //         padding: const EdgeInsets.symmetric(horizontal: 8),
                  //         child: Text(
                  //           "Or Login with fingerprint".tr,
                  //           style: AppFont.font10w400Black,
                  //         ),
                  //       ),
                  //       const Expanded(
                  //           child: Divider(
                  //         thickness: 1,
                  //         color: Colors.grey,
                  //       )),
                  //     ],
                  //   ),
                  //   Gap(24.h),
                  //   InkWell(
                  //     onTap: _localAuth,
                  //     child: Center(
                  //         child: SvgPicture.asset(
                  //       Assets.base.eye,
                  //     )),
                  //   ),
                  // ],
                ],
              ),
            ),
          )),
    );
  }
}
