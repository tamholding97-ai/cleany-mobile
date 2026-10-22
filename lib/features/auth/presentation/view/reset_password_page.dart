import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:Cleany/config/app_font.dart';
import 'package:Cleany/features/auth/domain/entities/password_reset_entities.dart';
import 'package:Cleany/features/auth/domain/use_cases/password_reset_flow_use_cases.dart';
import 'package:Cleany/features/auth/presentation/view/login_page.dart';
import 'package:Cleany/features/auth/presentation/manager/auth_provuder.dart';
import 'package:Cleany/helper/responsive.dart';
import 'package:Cleany/main.dart';
import 'package:Cleany/ui/shared_widgets/custom_filled_button.dart';
import 'package:Cleany/ui/shared_widgets/custom_reactive_form_consumer.dart';
import 'package:Cleany/ui/shared_widgets/custom_text_field.dart';
import 'package:Cleany/ui/shared_widgets/scaffold_back_ground.dart';
import 'package:Cleany/ui/ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:reactive_forms/reactive_forms.dart';

import '../../../../ui/shared_widgets/toggle_show_password_icon.dart';

/// Step 2: OTP + new password ([POST auth/reset-password]).
class ResetPasswordPage extends ConsumerStatefulWidget {
  const ResetPasswordPage({super.key, required this.email});

  final String email;

  @override
  ConsumerState<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends ConsumerState<ResetPasswordPage> {
  late final FormGroup _form;
  final _otpFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _rePasswordFocus = FocusNode();
  bool _loading = false;
  bool _resendBusy = false;

  @override
  void initState() {
    super.initState();
    _form = FormGroup(
      {
        'otp': FormControl<String>(
          validators: [
            Validators.required,
            Validators.minLength(4),
          ],
          value: '',
        ),
        'password': FormControl<String>(
          validators: [Validators.required, Validators.minLength(6)],
          value: '',
        ),
        're_password': FormControl<String>(
          validators: [Validators.required, Validators.minLength(6)],
          value: '',
        ),
      },
      validators: [Validators.mustMatch('password', 're_password')],
    );
  }

  @override
  void dispose() {
    _form.dispose();
    _otpFocus.dispose();
    _passwordFocus.dispose();
    _rePasswordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.valid) {
      _form.markAllAsTouched();
      return;
    }
    final otp = (_form.control('otp').value as String?)?.trim() ?? '';
    final password = (_form.control('password').value as String?) ?? '';
    setState(() => _loading = true);
    final res = await getIt<ResetPasswordUseCase>().call(
      ResetPasswordParams(
        email: widget.email,
        password: password,
        otp: otp,
      ),
    );
    if (!mounted) return;
    setState(() => _loading = false);
    res.fold(
      (f) => UIHelper.showAlert(f.message, type: DialogType.error),
      (_) {
        Get.snackbar(
          'Success'.tr,
          'Your password has been updated. You can sign in now.'.tr,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
        );
        Get.offAll(() => const LoginPage());
      },
    );
  }

  Future<void> _resendOtp() async {
    if (_resendBusy) return;
    setState(() => _resendBusy = true);
    final res =
        await getIt<SendPasswordResetOtpUseCase>().call(widget.email.trim());
    if (!mounted) return;
    setState(() => _resendBusy = false);
    res.fold(
      (f) => UIHelper.showAlert(f.message, type: DialogType.error),
      (r) {
        Get.snackbar(
          'Success'.tr,
          r.message,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    responsiveInit(context);
    return ScaffoldBackGround(
      title: 'Reset password'.tr,
      child: ReactiveForm(
        formGroup: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Gap(20.h),
              Text(
                'We sent a code to'.tr,
                style: AppFont.font14W500White.copyWith(color: Colors.black54),
              ),
              Gap(4.h),
              Text(
                widget.email,
                style: AppFont.font15W500Black.copyWith(
                  color: AppColor.backGroundColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Gap(24.h),
              Text(
                'Enter the code from your email, then choose a new password.'
                    .tr,
                style: AppFont.font14W500White.copyWith(
                  color: Colors.black87,
                  height: 1.45,
                ),
              ),
              Gap(24.h),
              CustomTextField(
                formControlName: 'otp',
                hintText: 'Verification code'.tr,
                focusNode: _otpFocus,
                inputType: TextInputType.number,
                textInputAction: TextInputAction.next,
                inputFormatter: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(12),
                ],
                iconDataPrefix: const Icon(
                  Icons.pin_outlined,
                  color: Colors.grey,
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: _resendBusy ? null : _resendOtp,
                  child: _resendBusy
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColor.backGroundColor,
                          ),
                        )
                      : Text(
                          'Resend code'.tr,
                          style: AppFont.font14W600Primary.copyWith(
                            color: AppColor.backGroundColor,
                          ),
                        ),
                ),
              ),
              Gap(12.h),
              CustomTextField(
                formControlName: 'password',
                hintText: 'New password'.tr,
                focusNode: _passwordFocus,
                textInputAction: TextInputAction.next,
                iconDataPrefix: const Icon(Icons.lock_outline, color: Colors.grey),
                iconButton: ToggleShowPasswordButton(
                  onTap: () {
                    ref.read(securePasswordProvider('rp_password').notifier).state =
                        !ref.read(securePasswordProvider('rp_password'));
                  },
                  showPass: ref.watch(securePasswordProvider('rp_password')),
                ),
                obscure: ref.watch(securePasswordProvider('rp_password')),
              ),
              Gap(12.h),
              CustomTextField(
                formControlName: 're_password',
                hintText: 'Confirm new password'.tr,
                focusNode: _rePasswordFocus,
                textInputAction: TextInputAction.done,
                onSubmittedAction: _submit,
                iconDataPrefix: const Icon(Icons.lock_outline, color: Colors.grey),
                iconButton: ToggleShowPasswordButton(
                  onTap: () {
                    ref
                        .read(securePasswordProvider('rp_re_password').notifier)
                        .state =
                        !ref.read(securePasswordProvider('rp_re_password'));
                  },
                  showPass: ref.watch(securePasswordProvider('rp_re_password')),
                ),
                obscure: ref.watch(securePasswordProvider('rp_re_password')),
              ),
              Gap(32.h),
              CustomReactiveFormValidationConsumer(
                formGroup: _form,
                builder: (context, form, _) {
                  return CustomFilledButton(
                    isLoading: _loading,
                    isValid: form.valid,
                    ignorePressOnNotValid: true,
                    color: Colors.black,
                    text: 'Update password'.tr,
                    textSize: 18,
                    onPressed: _submit,
                  );
                },
              ),
              Gap(20.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Remember your password? '.tr,
                    style: AppFont.font14W500White.copyWith(color: Colors.black87),
                  ),
                  InkWell(
                    onTap: () => Get.offAll(() => const LoginPage()),
                    child: Text(
                      'Sign in'.tr,
                      style: AppFont.font14W600Primary.copyWith(
                        color: AppColor.backGroundColor,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
