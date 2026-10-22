import 'package:Cleany/features/order/data/models/get_order_model.dart';
import 'package:Cleany/helper/localized_text.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class TrackOrderServiceSummary extends StatelessWidget {
  const TrackOrderServiceSummary({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final name = () {
      final t = localizedText(
        order.serviceName,
        order.serviceNameAr,
        context,
      ).trim();
      return t.isEmpty ? 'Service'.tr : t;
    }();
    final hours = order.hours;
    final qty = hours != null && hours > 0
        ? 'hours_qty'.trParams({'n': '$hours'})
        : '-';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ORDER DETAILS'.tr,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade600,
            letterSpacing: 0.5,
          ),
        ),
        const Gap(8),
        Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.local_laundry_service_outlined,
                size: 18,
                color: Color(0xFF6B7280),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                name,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF1F2937),
                ),
              ),
            ),
            Text(
              qty,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2937),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
