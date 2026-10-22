import 'package:Cleany/features/profile/view/privacy_policy_screen.dart';
import 'package:Cleany/helper/responsive.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:reactive_forms/reactive_forms.dart';

import '../../../../../../config/app_font.dart';
import '../../../../../../ui/shared_widgets/custom_filled_button.dart';
import '../../manager/auth_provuder.dart';
import 'register_login_prompt_row.dart';

/// Terms checkbox, submit, and link to login.
class RegisterAccountSubmitSection extends ConsumerWidget {
  const RegisterAccountSubmitSection({
    super.key,
    required this.formGroup,
    required this.agreedToTerms,
    required this.onAgreedChanged,
    required this.onSubmit,
  });

  final FormGroup formGroup;
  final bool agreedToTerms;
  final ValueChanged<bool> onAgreedChanged;
  final Future<void> Function() onSubmit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Gap(16.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: agreedToTerms,
              onChanged: (v) => onAgreedChanged(v ?? false),
              side: BorderSide(color: Colors.grey.shade600, width: 1.5),
              fillColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return AppColor.backGroundColor;
                }
                return Colors.white;
              }),
              checkColor: Colors.white,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: GestureDetector(
                  onTap: () {
                    Get.to(
                      PrivacyPolicyScreen(),
                    );
                  },
                  child: Text(
                    'I agree with our terms and condition and police service'.tr,
                    style: AppFont.font14W500White.copyWith(
                      color: Colors.black87,
                      decoration: TextDecoration.underline,
                      decorationColor: Colors.grey,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        Gap(24.h),
        ReactiveFormConsumer(
          builder: (context, form, child) {
            final isLoading = ref.watch(authNotifierProvider);
            final formOk = form.valid;
            final canSubmit = formOk && agreedToTerms;
            return CustomFilledButton(
              color: Colors.black,
              text: 'Register'.tr,
              textSize: 20,
              isLoading: isLoading,
              isValid: canSubmit,
              onPressed: () async {
                await onSubmit();
              },
            );
          },
        ),
        Gap(24.h),
        const RegisterLoginPromptRow(),
        const Gap(36),
      ],
    );
  }
}
