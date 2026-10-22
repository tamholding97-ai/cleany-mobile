import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/ui/shared_widgets/shimmer_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';

import '../../presentation/providers/device_location_provider.dart';

/// "Home" row showing current device location (reverse geocoded).
class ProfileHomeAddressCard extends ConsumerWidget {
  const ProfileHomeAddressCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncAddr = ref.watch(currentDeviceAddressProvider);

    return Container(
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFEEF4FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.home_outlined,
              color: AppColor.backGroundColor,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'address_card_home'.tr,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 4),
                asyncAddr.when(
                  data: (addr) => Text(
                    (addr != null && addr.isNotEmpty)
                        ? addr
                        : 'Unable to get your location'.tr,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  loading: () => const ShimmerLoader(
                    width: double.infinity,
                    height: 14,
                    borderRadius: 6,
                  ),
                  error: (_, __) => Text(
                    'Unable to get your location'.tr,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
