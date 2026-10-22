import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:Cleany/config/app_font.dart';
import 'package:Cleany/features/auth/presentation/view/reset_password_page.dart';
import 'package:Cleany/helper/responsive.dart';
import 'package:Cleany/main.dart';
import 'package:Cleany/ui/shared_widgets/custom_filled_button.dart';
import 'package:Cleany/ui/shared_widgets/custom_reactive_form_consumer.dart';
import 'package:Cleany/ui/shared_widgets/custom_text_field.dart';
import 'package:Cleany/ui/shared_widgets/scaffold_back_ground.dart';
import 'package:Cleany/ui/ui.dart';
import 'package:Cleany/features/auth/domain/use_cases/send_password_reset_otp_use_case.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:reactive_forms/reactive_forms.dart';

/// Step 1: collect email and call [POST auth/send-otp].
class ForgotPasswordEmailPage extends ConsumerStatefulWidget {
  const ForgotPasswordEmailPage({super.key});

  @override
  ConsumerState<ForgotPasswordEmailPage> createState() =>
      _ForgotPasswordEmailPageState();
}

class _ForgotPasswordEmailPageState
    extends ConsumerState<ForgotPasswordEmailPage> {
  late final FormGroup _form;
  final _emailFocus = FocusNode();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _form = FormGroup({
      'email': FormControl<String>(
        validators: [Validators.required, Validators.email],
        value: '',
      ),
    });
  }

  @override
  void dispose() {
    _form.dispose();
    _emailFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.valid) {
      _form.markAllAsTouched();
      return;
    }
    final email = (_form.control('email').value as String?)?.trim() ?? '';
    setState(() => _loading = true);
    final res = await getIt<SendPasswordResetOtpUseCase>().call(email);
    if (!mounted) return;
    setState(() => _loading = false);
    res.fold(
      (f) => UIHelper.showAlert(f.message, type: DialogType.error),
      (r) {
        Get.snackbar(
          'Success'.tr,
          r.message,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
        );
        Get.to(() => ResetPasswordPage(email: email));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    responsiveInit(context);
    return ScaffoldBackGround(
      title: 'Forgot password'.tr,
      child: ReactiveForm(
        formGroup: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Gap(24.h),
              Text(
                'forgot_password_email_instruction'.tr,
                textAlign: TextAlign.start,
                style: AppFont.font15W500Black.copyWith(
                  color: Colors.black87,
                  height: 1.45,
                ),
              ),
              Gap(28.h),
              Directionality(
                textDirection: TextDirection.ltr,
                child: CustomTextField(
                  formControlName: 'email',
                  hintText: 'Your email'.tr,
                  focusNode: _emailFocus,
                  inputType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  onSubmittedAction: _submit,
                  autofillHints: const [AutofillHints.email],
                  inputFormatter: [
                    FilteringTextInputFormatter.deny(RegExp(r'\s')),
                  ],
                  iconDataPrefix: const Icon(
                    Icons.email_outlined,
                    color: Colors.grey,
                  ),
                ),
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
                    text: 'Send code'.tr,
                    textSize: 18,
                    onPressed: _submit,
                  );
                },
              ),
              Gap(16.h),
              Center(
                child: TextButton(
                  onPressed: () => Get.back(),
                  child: Text(
                    'Back to sign in'.tr,
                    style: AppFont.font14W600Primary.copyWith(
                      color: AppColor.backGroundColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
