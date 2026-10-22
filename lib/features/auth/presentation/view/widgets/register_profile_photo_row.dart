import 'dart:io';

import 'package:Cleany/config/app_font.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

/// Avatar + pick / change profile image for registration (multipart `profile_photo`).
class RegisterProfilePhotoRow extends StatelessWidget {
  const RegisterProfilePhotoRow({
    super.key,
    required this.imagePath,
    required this.onPickTap,
  });

  final String? imagePath;
  final VoidCallback onPickTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: onPickTap,
          child: Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            clipBehavior: Clip.antiAlias,
            child: imagePath != null
                ? Image.file(
                    File(imagePath!),
                    fit: BoxFit.cover,
                  )
                : Icon(
                    Icons.add_a_photo_outlined,
                    size: 36,
                    color: Colors.grey.shade500,
                  ),
          ),
        ),
        const Gap(16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Profile photo'.tr,
                style: AppFont.font16W600Black,
              ),
              const Gap(4),
              Text(
                'Required for sign up'.tr,
                style: AppFont.font14W500White.copyWith(color: Colors.grey),
              ),
              TextButton(
                onPressed: onPickTap,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  foregroundColor: const Color(0xFF2676c7),
                ),
                child: Text(
                  imagePath == null ? 'Choose photo'.tr : 'Change photo'.tr,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
