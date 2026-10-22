import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/features/profile/view/edit_profile_screen.dart';
import 'package:Cleany/features/profile/view/widgets/security_screen_section.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

/// Static security information and shortcuts; matches profile / account styling.
class SecurityScreen extends StatelessWidget {
  const SecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(
            Icons.arrow_back_ios_new,
            size: 20,
            color: Color(0xFF1F2937),
          ),
        ),
        centerTitle: true,
        title: Text(
          'Security'.tr,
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SecurityScreenSection(
              title: 'Account security'.tr,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _bullet(Icons.lock_outline, 'Use a strong, unique password for your Cleany account.'.tr),
                  const Gap(10),
                  _bullet(Icons.phonelink_lock_outlined, 'Keep your phone and app updated for the latest protections.'.tr),
                ],
              ),
            ),
            const Gap(16),
            SecurityScreenSection(
              title: 'Password'.tr,
              child: Material(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: () => Get.to(() => const EditProfileScreen()),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    child: Row(
                      children: [
                        Icon(Icons.password_outlined, color: AppColor.backGroundColor, size: 22),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Change password'.tr,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1F2937),
                                ),
                              ),
                              const Gap(2),
                              Text(
                                'Update your password in Edit profile.'.tr,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right, color: Colors.grey.shade500, size: 22),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const Gap(16),
            SecurityScreenSection(
              title: 'Sessions & data'.tr,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _bullet(Icons.logout, 'Sign out from this device using Log out in My Account if you lose your phone.'.tr),
                  const Gap(10),
                  _bullet(Icons.shield_outlined, 'Cleany staff will never ask for your password by phone or email.'.tr),
                ],
              ),
            ),
            const Gap(16),
            SecurityScreenSection(
              title: 'Privacy'.tr,
              child: Text(
                'We use your account details only to provide the service and improve your experience. For full terms and privacy practices, refer to your service agreement or contact support.'.tr,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  color: Colors.grey.shade700,
                ),
              ),
            ),
            const Gap(24),
          ],
        ),
      ),
    );
  }

  static Widget _bullet(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColor.backGroundColor),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              height: 1.4,
              color: Colors.grey.shade700,
            ),
          ),
        ),
      ],
    );
  }
}
