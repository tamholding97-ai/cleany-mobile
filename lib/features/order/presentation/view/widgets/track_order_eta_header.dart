import 'package:Cleany/features/order/data/models/get_order_model.dart';
import 'package:Cleany/features/order/presentation/view/widgets/order_tracking_status_helpers.dart';
import 'package:Cleany/features/order/presentation/view/widgets/past_order_meta_formatters.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class TrackOrderEtaHeader extends StatelessWidget {
  const TrackOrderEtaHeader({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final dateStr = formatPastOrderMetaDate(order);
    final statusLabel = localizedOrderStatusLabel(order.status);
    final timeRange = pastOrderTimeRange(order);

    final primary =
        statusLabel.isEmpty ? 'order_status_in_progress'.tr : statusLabel;
    final secondary = <String>[];
    if (dateStr != '-') secondary.add(dateStr);
    if (timeRange.isNotEmpty) secondary.add(timeRange);

    final rtl = Directionality.of(context) == TextDirection.rtl;
    final lineStyle = TextStyle(
      fontSize: 13,
      color: Colors.grey.shade700,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment:
                rtl ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Text(
                orderStatusIsCancelled(order.status)
                    ? 'ORDER STATUS'.tr
                    : 'BOOKING'.tr,
                textAlign: rtl ? TextAlign.right : TextAlign.left,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade600,
                  letterSpacing: 0.5,
                ),
              ),
              const Gap(4),
              Text(
                primary,
                textAlign: rtl ? TextAlign.right : TextAlign.left,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2676C7),
                ),
              ),
              if (secondary.isNotEmpty) ...[
                const Gap(4),
                Text(
                  secondary.join(' · '),
                  textAlign: rtl ? TextAlign.right : TextAlign.left,
                  style: lineStyle,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
