import 'package:Cleany/core/enum/country_code.dart';
import 'package:Cleany/helper/responsive.dart';
import 'package:Cleany/ui/shared_widgets/country_code_language_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import '../../../../../../config/app_font.dart';
import '../../../../../../ui/shared_widgets/custom_text_field.dart';
import '../../../../../../ui/shared_widgets/toggle_show_password_icon.dart';
import '../../manager/auth_provuder.dart';

/// Name, email, phone, password fields under [ReactiveForm] ancestor.
class RegisterAccountFieldsColumn extends ConsumerWidget {
  const RegisterAccountFieldsColumn({
    super.key,
    required this.nameNode,
    required this.emailNode,
    required this.phoneNode,
    required this.passwordNode,
    required this.rePasswordNode,
    required this.selectedCountryCode,
    required this.onCountryChanged,
    required this.profilePhotoPath,
    required this.onPickPhoto,
    required this.onSubmitFromKeyboard,
  });

  final FocusNode nameNode;
  final FocusNode emailNode;
  final FocusNode phoneNode;
  final FocusNode passwordNode;
  final FocusNode rePasswordNode;
  final CountryCode selectedCountryCode;
  final ValueChanged<CountryCode> onCountryChanged;
  final String? profilePhotoPath;
  final VoidCallback onPickPhoto;
  final Future<void> Function() onSubmitFromKeyboard;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Join Cleany! 👋'.tr,
          style: AppFont.font20W600White.copyWith(color: Colors.black),
        ),
        const Gap(24),
        CustomTextField(
          hintText: 'name'.tr,
          formControlName: 'name',
          focusNode: nameNode,
          textInputAction: TextInputAction.next,
          iconDataPrefix: const Icon(Icons.person, color: Colors.grey),
          borderRadius: BorderRadius.circular(12),
        ),
        Gap(16.h),
        CustomTextField(
          hintText: 'Email'.tr,
          formControlName: 'email',
          focusNode: emailNode,
          inputType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          iconDataPrefix: const Icon(Icons.email, color: Colors.grey),
          borderRadius: BorderRadius.circular(12),
        ),
        Gap(16.h),
        CustomTextField(
          formControlName: 'phone',
          hintText: 'phone number'.tr,
          focusNode: phoneNode,
          inputType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          iconDataPrefix: CountryCodeLanguagePicker(
            selectedCountry: selectedCountryCode,
            onCountryCodeChanged: onCountryChanged,
          ),
          inputFormatter: [FilteringTextInputFormatter.digitsOnly],
        ),
        Gap(16.h),
        CustomTextField(
          formControlName: 'password',
          hintText: 'Enter Your Password'.tr,
          focusNode: passwordNode,
          textInputAction: TextInputAction.next,
          iconDataPrefix: const Icon(Icons.lock, color: Colors.grey),
          iconButton: ToggleShowPasswordButton(
            onTap: () {
              ref.read(securePasswordProvider('password').notifier).state =
                  !ref.read(securePasswordProvider('password'));
            },
            showPass: ref.watch(securePasswordProvider('password')),
          ),
          obscure: ref.watch(securePasswordProvider('password')),
        ),
        Gap(16.h),
        CustomTextField(
          formControlName: 're_password',
          hintText: 'Re-Enter Your Password'.tr,
          focusNode: rePasswordNode,
          textInputAction: TextInputAction.done,
          onSubmittedAction: () {
            onSubmitFromKeyboard();
          },
          iconDataPrefix: const Icon(Icons.lock, color: Colors.grey),
          iconButton: ToggleShowPasswordButton(
            onTap: () {
              ref.read(securePasswordProvider('re_password').notifier).state =
                  !ref.read(securePasswordProvider('re_password'));
            },
            showPass: ref.watch(securePasswordProvider('re_password')),
          ),
          obscure: ref.watch(securePasswordProvider('re_password')),
        ),
      ],
    );
  }
}
