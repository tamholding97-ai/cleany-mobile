import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/features/order/data/models/get_order_model.dart';
import 'package:Cleany/helper/localized_text.dart';
import 'package:Cleany/features/order/presentation/view/widgets/past_order_detail_meta_row.dart';
import 'package:Cleany/features/order/presentation/view/widgets/past_order_meta_formatters.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class PastOrderMetaCard extends StatelessWidget {
  const PastOrderMetaCard({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final title = () {
      final t = localizedText(
        order.serviceName,
        order.serviceNameAr,
        context,
      ).trim();
      return t.isEmpty ? 'Service'.tr : t;
    }();
    final orderIdLabel = order.id != null ? 'ORD-${order.id}' : '-';
    final dateLabel = formatPastOrderMetaDate(order);
    final timeRange = pastOrderTimeRange(order);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ORDER ID'.tr,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const Gap(4),
                  Text(
                    orderIdLabel,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () {},
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColor.backGroundColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'REORDER'.tr,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2676C7),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const Gap(16),
          PastOrderDetailMetaRow(label: 'DATE'.tr, value: dateLabel),
          const Gap(12),
          PastOrderDetailMetaRow(label: 'SERVICE'.tr, value: title),
          if (timeRange.isNotEmpty) ...[
            const Gap(12),
            PastOrderDetailMetaRow(label: 'TIME'.tr, value: timeRange),
          ],
        ],
      ),
    );
  }
}
