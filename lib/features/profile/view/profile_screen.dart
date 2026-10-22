import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/core/enum/language.dart';
import 'package:Cleany/core/guest_mode_guard.dart';
import 'package:Cleany/core/service/auth_service.dart';
import 'package:Cleany/core/service/localization_service/localization_service.dart';
import 'package:Cleany/core/service/local_data_manager.dart';
import 'package:Cleany/features/auth/domain/use_cases/delete_account_use_case.dart';
import 'package:Cleany/features/auth/domain/use_cases/login_user_use_case.dart';
import 'package:Cleany/features/favourites/presentation/view/favourites_screen.dart';
import 'package:Cleany/features/notifications/presentation/view/notifications_screen.dart';
import 'package:Cleany/features/profile/view/edit_profile_screen.dart';
import 'package:Cleany/features/profile/view/privacy_policy_screen.dart';
import 'package:Cleany/features/profile/view/security_screen.dart';
import 'package:Cleany/features/profile/view/widgets/profile_home_address_card.dart';
import 'package:Cleany/features/auth/presentation/view/login_page.dart';
import 'package:Cleany/gen/assets.gen.dart';
import 'package:Cleany/main.dart';
import 'package:Cleany/ui/shared_widgets/shimmer_loader.dart';
import 'package:Cleany/ui/ui.dart';
import 'package:Cleany/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:get/get.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _deletingAccount = false;

  Future<void> _clearLocalSessionAndOpenLogin() async {
    await dataManager.deleteToken();
    await dataManager.deleteUser();
    await dataManager.setGuestMode(false);
    if (!mounted) return;
    ref.read(userProvider.notifier).state = null;
    Get.offAll(() => const LoginPage());
  }

  Future<void> _logout() async {
    try {
      final res = await getIt<LogOutUserUseCase>().call();
      res.fold((_) {}, (_) {});
    } catch (_) {}
    await _clearLocalSessionAndOpenLogin();
  }

  Future<void> _confirmDeleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete account'.tr),
        content: Text(
          'This will permanently delete your account and data on our servers. You will need to register again to use Cleany. This cannot be undone.'
              .tr,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Cancel'.tr),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: const Color(0xFFDC2626)),
            child: Text('Delete'.tr),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _deletingAccount = true);
    try {
      final result = await getIt<DeleteAccountUseCase>().call();
      if (!mounted) return;
      await result.fold(
        (failure) async {
          if (!mounted) return;
          UIHelper.showAlert(
            failure.message,
            context: context,
            type: DialogType.error,
          );
        },
        (_) async {
          await _clearLocalSessionAndOpenLogin();
        },
      );
    } finally {
      if (mounted) setState(() => _deletingAccount = false);
    }
  }

  Widget _buildProfilePhoto(UserModel? user) {
    const w = 120.0;
    const h = 120.0;
    final raw = user?.profilePhoto;
    final s = raw?.toString().trim() ?? '';
    if (s.startsWith('http')) {
      return Image.network(
        s,
        fit: BoxFit.cover,
        width: w,
        height: h,
        errorBuilder: (_, __, ___) => Image.asset(
          Assets.base.profile.path,
          fit: BoxFit.cover,
          width: w,
          height: h,
        ),
      );
    }
    return Image.asset(
      s.isNotEmpty ? s : Assets.base.profile.path,
      fit: BoxFit.cover,
      width: w,
      height: h,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider) ?? dataManager.getUser();
    final hasAccount = !GuestModeGuard.requiresSignIn;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        
        centerTitle: true,
        title: Text(
          'My Account'.tr,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1F2937),
          ),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFFDF2F0),
                    border: Border.all(color: const Color(0xFF93C5FD), width: 3),
                  ),
                  child: ClipOval(
                    child: _buildProfilePhoto(user),
                  ),
                ),
                // Positioned(
                //   right: 0,
                //   bottom: 0,
                //   child: Container(
                //     width: 36,
                //     height: 36,
                //     decoration: BoxDecoration(
                //       color: AppColor.backGroundColor,
                //       shape: BoxShape.circle,
                //       border: Border.all(color: Colors.white, width: 2),
                //     ),
                //     child: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
                //   ),
                // ),
              ],
            ),
            const SizedBox(height: 16),
             Text(
             user?.name ?? '',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
            ),
            // const SizedBox(height: 4),
            // Text(
            //   'PLATINUM MEMBER SINCE 2023',
            //   style: TextStyle(
            //     fontSize: 11,
            //     fontWeight: FontWeight.w500,
            //     color: Colors.grey.shade600,
            //     letterSpacing: 0.8,
            //   ),
            // ),
            const SizedBox(height: 32),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                'PERSONAL DETAILS'.tr,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade600,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.person_outline, color: Color(0xFF6B7280), size: 22),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'FULL NAME'.tr,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade600,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                               Text(
                                user?.name ?? 'Guest User'.tr,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1F2937),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: Colors.grey.shade200),
                  if (_hasEmail(user)) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3F4F6),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.email_outlined,
                                color: Color(0xFF6B7280), size: 22),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'EMAIL ADDRESS'.tr,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade600,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  user?.email?.trim() ?? '',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1F2937),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (_hasEmail(user) && _hasPhone(user))
                    Divider(height: 1, color: Colors.grey.shade200),
                  if (_hasPhone(user))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3F4F6),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.phone_outlined,
                                color: Color(0xFF6B7280), size: 22),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'MOBILE NUMBER'.tr,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade600,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  user?.phone?.trim() ?? '',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1F2937),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'SAVED ADDRESSES'.tr,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                    letterSpacing: 0.8,
                  ),
                ),
                // GestureDetector(
                //   onTap: () {},
                //   child: Text(
                //     'MANAGE',
                //     style: TextStyle(
                //       fontSize: 12,
                //       fontWeight: FontWeight.w600,
                //       color: AppColor.backGroundColor,
                //     ),
                //   ),
                // ),
              ],
            ),
            const SizedBox(height: 12),
            const ProfileHomeAddressCard(),
            const SizedBox(height: 28),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                'ACCOUNT SETTINGS'.tr,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    child: Row(
                      children: [
                        const Icon(Icons.language_outlined,
                            color: Color(0xFF6B7280), size: 22),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Language'.tr,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                        ),
                        DropdownButton<Language>(
                          value: localeService.getLocale(),
                          underline: const SizedBox.shrink(),
                          items: Language.values
                              .map(
                                (e) => DropdownMenuItem<Language>(
                                  value: e,
                                  child: Text(e.name.tr),
                                ),
                              )
                              .toList(),
                          onChanged: (v) async {
                            if (v == null) return;
                            await localeService.changeLocale(v);
                            if (mounted) setState(() {});
                          },
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: Colors.grey.shade200),
                  if (hasAccount) ...[
                    InkWell(
                      onTap: () => Get.to(() => const EditProfileScreen()),
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEEF4FF),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.menu, color: AppColor.backGroundColor, size: 22),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                'Edit Profile'.tr,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF1F2937),
                                ),
                              ),
                            ),
                            Icon(Icons.chevron_right, color: Colors.grey.shade500, size: 24),
                          ],
                        ),
                      ),
                    ),
                    Divider(height: 1, color: Colors.grey.shade200, indent: 74),
                  ],
                  InkWell(
                    onTap: () => Get.to(() => const FavouritesScreen()),
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: const Color(0xFFEEF4FF),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.favorite_outline,
                                color: AppColor.backGroundColor, size: 22),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              'Favourites'.tr,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF1F2937),
                              ),
                            ),
                          ),
                          Icon(Icons.chevron_right,
                              color: Colors.grey.shade500, size: 24),
                        ],
                      ),
                    ),
                  ),
                  Divider(height: 1, color: Colors.grey.shade200, indent: 74),
                  InkWell(
                    onTap: () => Get.to(() => const NotificationsScreen()),
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: const Color(0xFFEEF4FF),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.notifications_outlined, color: AppColor.backGroundColor, size: 22),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              'Notifications'.tr,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF1F2937),
                              ),
                            ),
                          ),
                          Icon(Icons.chevron_right, color: Colors.grey.shade500, size: 24),
                        ],
                      ),
                    ),
                  ),
                  Divider(height: 1, color: Colors.grey.shade200, indent: 74),
                  InkWell(
                    onTap: () => Get.to(() => const PrivacyPolicyScreen()),
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: const Color(0xFFEEF4FF),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.privacy_tip_outlined,
                              color: AppColor.backGroundColor,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              'Privacy Policy'.tr,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF1F2937),
                              ),
                            ),
                          ),
                          Icon(Icons.chevron_right,
                              color: Colors.grey.shade500, size: 24),
                        ],
                      ),
                    ),
                  ),
                  Divider(height: 1, color: Colors.grey.shade200, indent: 74),
                  if (hasAccount)
                    InkWell(
                      onTap: () => Get.to(() => const SecurityScreen()),
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEEF4FF),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.security_outlined, color: AppColor.backGroundColor, size: 22),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                'Security'.tr,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF1F2937),
                                ),
                              ),
                            ),
                            Icon(Icons.chevron_right, color: Colors.grey.shade500, size: 24),
                          ],
                        ),
                      ),
                    ),
                  if (hasAccount)
                    Divider(height: 1, color: Colors.grey.shade200, indent: 74),
                  if (hasAccount)
                    InkWell(
                      onTap: _deletingAccount ? null : _confirmDeleteAccount,
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF1F1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.person_off_outlined,
                                color: Color(0xFFB91C1C),
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                'Delete account'.tr,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFFB91C1C),
                                ),
                              ),
                            ),
                            Icon(Icons.chevron_right,
                                color: Colors.grey.shade500, size: 24),
                          ],
                        ),
                      ),
                    ),
                  if (hasAccount)
                    Divider(height: 1, color: Colors.grey.shade200, indent: 74),
                  InkWell(
                    onTap: _deletingAccount ? null : _logout,
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEE2E2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.logout, color: Color(0xFFDC2626), size: 22),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              'Log Out'.tr,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFFDC2626),
                              ),
                            ),
                          ),
                          Icon(Icons.chevron_right, color: Colors.grey.shade500, size: 24),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Gap(110),
          ],
        ),
          ),
          if (_deletingAccount)
            Positioned.fill(
              child: ColoredBox(
                color: Colors.black.withValues(alpha: 0.35),
                child: const Center(
                  child: ShimmerLoader(
                    width: 48,
                    height: 48,
                    borderRadius: 24,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

bool _hasEmail(UserModel? u) {
  if (u == null) return false;
  final e = u.email?.trim();
  return e != null && e.isNotEmpty;
}

bool _hasPhone(UserModel? u) {
  if (u == null) return false;
  final p = u.phone?.trim();
  return p != null && p.isNotEmpty;
}
