import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Displays Cleany privacy policy. Replace body copy with your final legal text or a WebView URL.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const Color _headingColor = Color(0xFF1F2937);
  static const Color _bodyColor = Color(0xFF4B5563);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          color: _headingColor,
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Privacy Policy'.tr,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: _headingColor,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Last updated'.tr,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'April 2026'.tr,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 24),
            _section(
              title: 'Introduction'.tr,
              body:
                  'Cleany ("we", "our", or "us") respects your privacy. This policy describes how we collect, use, and protect your information when you use our mobile application and related services.'
                      .tr,
            ),
            _section(
              title: 'Information we collect'.tr,
              body:
                  'We may collect information you provide directly (such as name, email, phone number, and address for bookings), device and usage data, and push notification tokens to send you service updates.'
                      .tr,
            ),
            _section(
              title: 'How we use your information'.tr,
              body:
                  'We use your information to provide and improve our laundry and cleaning services, process orders, communicate with you, authenticate your account, and comply with legal obligations.'
                      .tr,
            ),
            _section(
              title: 'Data sharing'.tr,
              body:
                  'We do not sell your personal data. We may share information with service providers who assist our operations (for example, payment or cloud hosting), when required by law, or with your consent.'
                      .tr,
            ),
            _section(
              title: 'Security'.tr,
              body:
                  'We implement appropriate technical and organizational measures to protect your personal data. No method of transmission over the internet is completely secure.'
                      .tr,
            ),
            _section(
              title: 'Your rights'.tr,
              body:
                  'Depending on your location, you may have rights to access, correct, or delete your personal data, or to object to certain processing. Contact us using the details below to make a request.'
                      .tr,
            ),
            _section(
              title: 'Changes to this policy'.tr,
              body:
                  'We may update this policy from time to time. We will notify you of material changes through the app or other appropriate means.'
                      .tr,
            ),
            _section(
              title: 'Contact us'.tr,
              body:
                  'If you have questions about this Privacy Policy, please contact us through the support options provided in the Cleany app or on our website.'
                      .tr,
            ),
          ],
        ),
      ),
    );
  }

  Widget _section({required String title, required String body}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: _headingColor,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: const TextStyle(
              fontSize: 15,
              height: 1.5,
              color: _bodyColor,
            ),
          ),
        ],
      ),
    );
  }
}
