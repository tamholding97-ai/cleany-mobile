import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/core/guest_mode_guard.dart';
import 'package:Cleany/features/auth/presentation/view/login_page.dart';
import 'package:Cleany/features/auth/presentation/view/register_page.dart';
import 'package:Cleany/features/notifications/data/models/notification_models.dart';
import 'package:Cleany/features/notifications/domain/use_cases/notifications_use_cases.dart';
import 'package:Cleany/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:Cleany/features/notifications/presentation/view/widgets/notification_list_tile.dart';
import 'package:Cleany/helper/riverpod.dart';
import 'package:Cleany/ui/shared_widgets/shimmer_loader.dart';
import 'package:Cleany/main.dart';
import 'package:Cleany/ui/ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool _markAllBusy = false;

  Future<void> _markAllRead() async {
    if (_markAllBusy) return;
    setState(() => _markAllBusy = true);
    final res = await getIt<MarkAllNotificationsReadUseCase>().call();
    if (!mounted) return;
    setState(() => _markAllBusy = false);
    res.fold(
      (l) => UIHelper.showSnackBar(l.message, context),
      (_) => ref.invalidate(fetchNotificationsProvider),
    );
  }

  Future<void> _onTileTap(AppNotification item) async {
    final id = item.id;
    if (id == null) return;
    if (!item.read) {
      final res = await getIt<MarkNotificationReadUseCase>().call(id);
      if (!mounted) return;
      res.fold(
        (l) => UIHelper.showSnackBar(l.message, context),
        (_) => ref.invalidate(fetchNotificationsProvider),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (GuestModeGuard.requiresSignIn) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5F6FA),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF1F2937)),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            'Notifications'.tr,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
            ),
          ),
          centerTitle: true,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.notifications_outlined,
                    size: 64, color: Colors.grey.shade400),
                const Gap(20),
                Text(
                  'Please login to view your notifications'.tr,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade800,
                    height: 1.35,
                  ),
                ),
                const Gap(28),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Get.to(() => const LoginPage()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.backGroundColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Login'.tr,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const Gap(12),
                TextButton(
                  onPressed: () => Get.to(() => const RegisterPage()),
                  child: Text(
                    'Register'.tr,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColor.backGroundColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final async = ref.watch(fetchNotificationsProvider);
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF1F2937)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Notifications'.tr,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1F2937),
          ),
        ),
        centerTitle: true,
        actions: [
          async.maybeWhen(
            data: (page) {
              if (page.items.isEmpty) return const SizedBox.shrink();
              return TextButton(
                onPressed: _markAllBusy ? null : _markAllRead,
                child: _markAllBusy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: ShimmerLoader(
                          width: 20,
                          height: 20,
                          borderRadius: 10,
                        ),
                      )
                    : Text('Read all'.tr),
              );
            },
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: async.customWhen(
        ref: ref,
        refreshable: fetchNotificationsProvider.future,
        data: (page) {
          if (page.items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.notifications_none,
                        size: 64, color: Colors.grey.shade400),
                    const Gap(16),
                    Text(
                      'No notifications'.tr,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const Gap(8),
                    Text(
                      "You're all caught up.".tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () => ref.refresh(fetchNotificationsProvider.future),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              itemCount: page.items.length + 1,
              separatorBuilder: (_, i) {
                if (i == 0) return const Gap(4);
                return const Gap(10);
              },
              itemBuilder: (context, i) {
                if (i == 0) {
                  return Text(
                    'notifications_count_footer'
                        .trParams({'count': '${page.meta.total}'}),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  );
                }
                final item = page.items[i - 1];
                return NotificationListTile(
                  item: item,
                  onTap: () => _onTileTap(item),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
