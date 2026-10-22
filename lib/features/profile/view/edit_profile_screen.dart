import 'dart:io';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/core/service/auth_service.dart';
import 'package:Cleany/core/service/image_picker_cropper.dart';
import 'package:Cleany/core/service/local_data_manager.dart';
import 'package:Cleany/features/auth/domain/entities/update_account_params.dart';
import 'package:Cleany/features/auth/domain/use_cases/update_account_use_case.dart';
import 'package:Cleany/gen/assets.gen.dart';
import 'package:Cleany/main.dart';
import 'package:Cleany/ui/shared_widgets/custom_filled_button.dart';
import 'package:Cleany/ui/ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:reactive_forms/reactive_forms.dart';

import 'widgets/edit_profile_labeled_field.dart';
import 'widgets/edit_profile_password_block.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _passwordController;
  late final TextEditingController _confirmPasswordController;

  bool _loading = false;
  /// New photo chosen by user; uploaded as `profile_photo` on save.
  String? _pickedPhotoPath;

  @override
  void initState() {
    super.initState();
    final u = dataManager.getUser();
    _nameController = TextEditingController(text: u?.name ?? '');
    _emailController = TextEditingController(text: u?.email ?? '');
    _phoneController = TextEditingController(text: u?.phone ?? '');
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  bool _isValidEmail(String v) {
    final s = v.trim();
    if (s.isEmpty) return false;
    return RegExp(r'^[\w\.+-]+@[\w-]+\.[\w.-]+$').hasMatch(s);
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final pass = _passwordController.text;
    final confirm = _confirmPasswordController.text;

    if (name.isEmpty) {
      UIHelper.showAlert(ValidationMessage.required.tr, type: DialogType.warning);
      return;
    }
    if (!_isValidEmail(email)) {
      UIHelper.showAlert(ValidationMessage.email.tr, type: DialogType.warning);
      return;
    }
    if (phone.isEmpty) {
      UIHelper.showAlert('phone number'.tr, type: DialogType.warning);
      return;
    }
    if (pass.isNotEmpty) {
      if (pass.length < 6) {
        UIHelper.showAlert(ValidationMessage.minLength.tr, type: DialogType.warning);
        return;
      }
      if (pass != confirm) {
        UIHelper.showAlert(ValidationMessage.mustMatch.tr, type: DialogType.warning);
        return;
      }
    }

    setState(() => _loading = true);
    final res = await getIt<UpdateAccountUseCase>().call(
      UpdateAccountParams(
        name: name,
        email: email,
        phone: phone,
        password: pass.isEmpty ? null : pass,
        profilePhotoPath: _pickedPhotoPath,
      ),
    );
    if (!mounted) return;
    setState(() => _loading = false);

    res.fold(
      (failure) {
        UIHelper.showAlert(failure.message, type: DialogType.error);
      },
      (user) {
        ref.read(userProvider.notifier).state = user;
        Get.back();
        Get.snackbar('Profile updated'.tr, '');
      },
    );
  }

  Future<void> _pickPhoto() async {
    final file = await getIt<ImagePickerService>().pickImage();
    if (file != null && mounted) {
      setState(() => _pickedPhotoPath = file.path);
    }
  }

  Widget _buildAvatar() {
    const size = 112.0;
    Widget image;
    if (_pickedPhotoPath != null) {
      image = Image.file(
        File(_pickedPhotoPath!),
        fit: BoxFit.cover,
        width: size,
        height: size,
      );
    } else {
      final raw = dataManager.getUser()?.profilePhoto;
      final s = raw?.toString().trim() ?? '';
      if (s.startsWith('http')) {
        image = Image.network(
          s,
          fit: BoxFit.cover,
          width: size,
          height: size,
          errorBuilder: (_, __, ___) => Image.asset(
            Assets.base.profile.path,
            fit: BoxFit.cover,
            width: size,
            height: size,
          ),
        );
      } else {
        image = Image.asset(
          s.isNotEmpty ? s : Assets.base.profile.path,
          fit: BoxFit.cover,
          width: size,
          height: size,
        );
      }
    }

    return Center(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF93C5FD), width: 3),
              color: const Color(0xFFFDF2F0),
            ),
            child: ClipOval(child: image),
          ),
          Positioned(
            right: -2,
            bottom: -2,
            child: Material(
              color: AppColor.backGroundColor,
              shape: const CircleBorder(),
              elevation: 2,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: _loading ? null : _pickPhoto,
                child: const Padding(
                  padding: EdgeInsets.all(10),
                  child: Icon(Icons.camera_alt, color: Colors.white, size: 22),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF1F2937)),
          onPressed: () => Get.back(),
        ),
        centerTitle: true,
        title: Text(
          'Edit Profile'.tr,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1F2937),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildAvatar(),
            const Gap(20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  EditProfileLabeledField(
                    label: 'FULL NAME'.tr,
                    hint: 'name'.tr,
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.name],
                  ),
                  const Gap(18),
                  EditProfileLabeledField(
                    label: 'EMAIL ADDRESS'.tr,
                    hint: 'email'.tr,
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                  ),
                  const Gap(18),
                  EditProfileLabeledField(
                    label: 'MOBILE NUMBER'.tr,
                    hint: 'phone number'.tr,
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    autofillHints: const [AutofillHints.telephoneNumber],
                  ),
                  const Gap(18),
                  EditProfilePasswordBlock(
                    passwordController: _passwordController,
                    confirmPasswordController: _confirmPasswordController,
                  ),
                ],
              ),
            ),
            const Gap(28),
            CustomFilledButton(
              color: Colors.black,
              fontColor: Colors.white,
              text: 'Save changes'.tr,
              isLoading: _loading,
              isValid: true,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
