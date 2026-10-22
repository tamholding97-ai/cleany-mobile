import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/features/order/presentation/view/widgets/order_tracking_status_helpers.dart';
import 'package:Cleany/helper/localized_text.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class PastOrderStatusBanner extends StatelessWidget {
  const PastOrderStatusBanner({
    super.key,
    required this.status,
    this.statusAr,
  });

  final String? status;
  final String? statusAr;

  @override
  Widget build(BuildContext context) {
    final fromApi =
        localizedText(status, statusAr, context).trim();
    final display = fromApi.isNotEmpty
        ? fromApi
        : ((status ?? '').trim().isEmpty
            ? '-'
            : localizedOrderStatusLabel(status));
    final color = _bannerColor(status);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'STATUS'.tr,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                const Gap(4),
                Text(
                  display,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(
              _iconForStatus(status),
              color: color,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  static Color _bannerColor(String? r) {
    final s = r?.toLowerCase() ?? '';
    if (s.contains('complete') ||
        s.contains('success') ||
        s.contains('done')) {
      return const Color(0xFF22C55E);
    }
    if (s.contains('cancel') || s.contains('fail')) {
      return const Color(0xFFDC2626);
    }
    if (s.contains('pending') || s.contains('process')) {
      return AppColor.backGroundColor;
    }
    return const Color(0xFF6B7280);
  }

  static IconData _iconForStatus(String? r) {
    final s = r?.toLowerCase() ?? '';
    if (s.contains('cancel') || s.contains('fail')) return Icons.close;
    if (s.contains('pending') || s.contains('process')) {
      return Icons.schedule;
    }
    return Icons.check;
  }
}
