import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

import 'edit_profile_labeled_field.dart';

/// Optional new password + confirm with visibility toggles.
class EditProfilePasswordBlock extends StatefulWidget {
  const EditProfilePasswordBlock({
    super.key,
    required this.passwordController,
    required this.confirmPasswordController,
  });

  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;

  @override
  State<EditProfilePasswordBlock> createState() =>
      _EditProfilePasswordBlockState();
}

class _EditProfilePasswordBlockState extends State<EditProfilePasswordBlock> {
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'leave_password_empty_hint'.tr,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
        const Gap(10),
        EditProfileLabeledField(
          label: 'New password'.tr,
          hint: 'Enter Your Password'.tr,
          controller: widget.passwordController,
          obscure: _obscurePassword,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.newPassword],
          suffix: IconButton(
            icon: Icon(
              _obscurePassword
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: Colors.grey.shade600,
              size: 22,
            ),
            onPressed: () =>
                setState(() => _obscurePassword = !_obscurePassword),
          ),
        ),
        // const Gap(18),
        // EditProfileLabeledField(
        //   label: 'Re-Enter Your Password'.tr,
        //   hint: 'Re-Enter Your Password'.tr,
        //   controller: widget.confirmPasswordController,
        //   obscure: _obscureConfirm,
        //   textInputAction: TextInputAction.done,
        //   autofillHints: const [AutofillHints.newPassword],
        //   suffix: IconButton(
        //     icon: Icon(
        //       _obscureConfirm
        //           ? Icons.visibility_outlined
        //           : Icons.visibility_off_outlined,
        //       color: Colors.grey.shade600,
        //       size: 22,
        //     ),
        //     onPressed: () =>
        //         setState(() => _obscureConfirm = !_obscureConfirm),
        //   ),
        // ),
      ],
    );
  }
}
