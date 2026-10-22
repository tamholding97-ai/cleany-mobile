import 'package:Cleany/config/app_font.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../login_page.dart';

class RegisterLoginPromptRow extends StatelessWidget {
  const RegisterLoginPromptRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('Already have an account? '.tr, style: AppFont.font14W500White.copyWith(color: Colors.black87)),
        InkWell(
          onTap: () => Get.offAll(() => const LoginPage()),
          child: Text(
            'Login'.tr,
            style: AppFont.font14W500White.copyWith(
              decoration: TextDecoration.underline,
              color: AppColor.black,
              decorationColor: AppColor.black,
            ),
          ),
        ),
      ],
    );
  }
}
