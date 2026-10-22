import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/features/order/presentation/manager/fetch_order_provider.dart';
import 'package:Cleany/features/order/presentation/view/widget/order_empty_placeholder.dart';
import 'package:Cleany/features/order/presentation/view/past_order_details_screen.dart';
import 'package:Cleany/features/order/presentation/view/widgets/order_tracking_status_helpers.dart';
import 'package:Cleany/helper/localized_text.dart';
import 'package:Cleany/helper/riverpod.dart';
import 'package:Cleany/ui/shared_widgets/shimmer_loader.dart';
import 'package:Cleany/ui/shared_widgets/shimmer_skeletons.dart';
import 'package:gap/gap.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class FeaturedPastOrdersWidget extends ConsumerWidget {
   FeaturedPastOrdersWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    final orders=ref.watch(fetchOrderProvider);
    return orders.customWhen(
        ref: ref,
        refreshable: fetchOrderProvider.future,
        loading: () => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ShimmerLoader(width: 140, height: 13, borderRadius: 6),
            const Gap(12),
            for (var i = 0; i < 3; i++)
              Padding(
                padding: EdgeInsets.only(bottom: i < 2 ? 12 : 0),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColor.shipmentTileColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const ShimmerListTile(
                    lineCount: 3,
                    leadingSize: 44,
                  ),
                ),
              ),
          ],
        ),
        data: (orders) {
          final list = orders.allOrders;
          if (list == null || list.isEmpty) {
            return OrderEmptyPlaceholder(
              message:
                  'No past orders yet. Completed bookings will show up in this list.',
            );
          }
          return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
          Text(
                  'PAST ORDERS'.tr,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4B5563),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 12),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final order = list[index];
                    IconData iconData = Icons.local_laundry_service_outlined;
                    final serviceName = (order.serviceName ?? '').toLowerCase();
                    if (serviceName.contains('shirt') ||
                        serviceName.contains('formal')) {
                      iconData = Icons.checkroom_outlined;
                    } else if (serviceName.contains('curtain')) {
                      iconData = Icons.curtains_outlined;
                    }

                    final bookingDate = order.bookingDate != null
                        ? DateFormat('MMM dd').format(order.bookingDate!)
                        : '';
                    final totalPrice = (order.totalPrice ?? '').trim();
                    final dateCostText = totalPrice.isNotEmpty
                        ? '$bookingDate • \$$totalPrice'
                        : bookingDate;

                    return GestureDetector(
                      onTap: () => Get.to(
                        () => PastOrderDetailsScreen(order: order),
                      ),
                      child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 12,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3F4F6),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(iconData, color: const Color(0xFF6B7280), size: 24),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  localizedText(
                                    order.serviceName,
                                    order.serviceNameAr,
                                    context,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1F2937),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  dateCostText,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              Text(
                                () {
                                  final t = localizedText(
                                    order.status,
                                    order.statusAr,
                                    context,
                                  ).trim();
                                  return t.isNotEmpty
                                      ? t
                                      : localizedOrderStatusLabel(
                                          order.status,
                                        );
                                }(),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Icon(Icons.arrow_forward_ios, size: 12, color: Colors.grey.shade500),
                            ],
                          ),
                        ],
                      ),
                    ),
                    );
                  },
                ),
            
      ],
    );
  });}
}