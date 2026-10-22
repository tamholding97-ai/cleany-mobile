import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:Cleany/core/enum/country_code.dart';
import 'package:Cleany/core/service/image_picker_cropper.dart';
import 'package:Cleany/core/validation/phone_country_validator.dart';
import 'package:Cleany/features/auth/domain/entities/create_account_params.dart';
import 'package:Cleany/features/auth/presentation/manager/auth_provuder.dart';
import 'package:Cleany/main.dart';
import 'package:Cleany/ui/shared_widgets/country_code_language_picker.dart';
import 'package:Cleany/ui/shared_widgets/scaffold_back_ground.dart';
import 'package:Cleany/ui/ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:reactive_forms/reactive_forms.dart';

import 'widgets/register_account_fields_column.dart';
import 'widgets/register_account_submit_section.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  late final FormGroup formGroup;
  final FocusNode nameNode = FocusNode();
  final FocusNode emailNode = FocusNode();
  final FocusNode phoneNode = FocusNode();
  final FocusNode passwordNode = FocusNode();
  final FocusNode rePasswordNode = FocusNode();
  CountryCode selectedCountryCode = CountryCode.qatar;
  String? _profilePhotoPath;
  bool _agreedToTerms = false;

  @override
  void initState() {
    super.initState();
    // mustMatch is a FormGroup-level validator (not a field validator); on a
    // single FormControl it always fails because validate() requires FormGroup.
    formGroup = FormGroup(
      {
        'name': FormControl<String>(validators: [Validators.required]),
        'email': FormControl<String>(validators: [
          Validators.required,
          Validators.email,
        ]),
        'phone': FormControl<String>(
          validators: [Validators.required],
          value: '',
        ),
        'password': FormControl<String>(
            validators: [Validators.required, Validators.minLength(6)]),
        're_password': FormControl<String>(validators: [
          Validators.required,
          Validators.minLength(6),
        ]),
      },
      validators: [Validators.mustMatch('password', 're_password')],
    );
    _applyPhoneValidators();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(selectedCountryCodeProvider.notifier).state =
          selectedCountryCode;
    });
  }

  void _applyPhoneValidators() {
    final phone = formGroup.control('phone') as FormControl<String>;
    phone.setValidators([
      Validators.required,
      Validators.delegate((control) {
        final raw = (control.value as String?)?.trim() ?? '';
        if (raw.isEmpty) return null;
        final msg = PhoneCountryValidator.validateNationalNumber(
          selectedCountryCode,
          raw,
        );
        return msg == null ? null : <String, dynamic>{'phoneCountry': msg};
      }),
    ]);
    phone.updateValueAndValidity(emitEvent: true);
  }

  Future<void> _submitRegister() async {
    if (!formGroup.valid) {
      formGroup.markAllAsTouched();
      return;
    }
    if (!_agreedToTerms) {
      UIHelper.showAlert(
        'Please accept the terms'.tr,
        type: DialogType.warning,
      );
      return;
    }
    final name = formGroup.control('name').value as String? ?? '';
    final email = formGroup.control('email').value as String? ?? '';
    final phoneRaw = formGroup.control('phone').value as String? ?? '';
    final password = formGroup.control('password').value as String? ?? '';
    try {
      await ref.read(authNotifierProvider.notifier).createAccount(
            CreateAccountParams(
              name: name.trim(),
              email: email.trim(),
              password: password,
              phone: _composePhone(phoneRaw),
              profilePhotoPath: _profilePhotoPath,
            ),
          );
    } catch (e) {
      UIHelper.showAlert(
        e.toString(),
        type: DialogType.error,
      );
    }
  }

  @override
  void dispose() {
    formGroup.dispose();
    nameNode.dispose();
    emailNode.dispose();
    phoneNode.dispose();
    passwordNode.dispose();
    rePasswordNode.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final file = await getIt<ImagePickerService>().pickImage();
    if (file != null && mounted) {
      setState(() => _profilePhotoPath = file.path);
    }
  }

  String _composePhone(String raw) {
    final trimmed = raw.trim();
    if (trimmed.startsWith('+')) return trimmed;
    return '${selectedCountryCode.code}$trimmed';
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldBackGround(
      title: '',
      isRoot: true,
      child: ReactiveForm(
        formGroup: formGroup,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Gap(40),
                RegisterAccountFieldsColumn(
                  nameNode: nameNode,
                  emailNode: emailNode,
                  phoneNode: phoneNode,
                  passwordNode: passwordNode,
                  rePasswordNode: rePasswordNode,
                  selectedCountryCode: selectedCountryCode,
                  onCountryChanged: (code) {
                    setState(() => selectedCountryCode = code);
                    _applyPhoneValidators();
                  },
                  profilePhotoPath: _profilePhotoPath,
                  onPickPhoto: _pickPhoto,
                  onSubmitFromKeyboard: _submitRegister,
                ),
                RegisterAccountSubmitSection(
                  formGroup: formGroup,
                  agreedToTerms: _agreedToTerms,
                  onAgreedChanged: (v) => setState(() => _agreedToTerms = v),
                  onSubmit: _submitRegister,
                ),
                 
              ],
            ),
          ),
        ),
      ),
    );
  }
}
