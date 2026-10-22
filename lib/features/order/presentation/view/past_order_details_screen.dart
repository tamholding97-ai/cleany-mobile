import 'package:Cleany/features/order/data/models/get_order_model.dart';
import 'package:Cleany/features/order/presentation/view/widgets/past_order_download_receipt_button.dart';
import 'package:Cleany/features/order/presentation/view/widgets/past_order_meta_card.dart';
import 'package:Cleany/features/order/presentation/view/widgets/past_order_payment_card.dart';
import 'package:Cleany/features/order/presentation/view/widgets/past_order_service_line_card.dart';
import 'package:Cleany/features/order/presentation/view/widgets/past_order_status_banner.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class PastOrderDetailsScreen extends StatelessWidget {
  const PastOrderDetailsScreen({
    super.key,
    required this.order,
  });

  final Order order;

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
        title: Text(
          'Order Details'.tr,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1F2937),
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PastOrderStatusBanner(
                status: order.status,
                statusAr: order.statusAr,
              ),
              const Gap(16),
              PastOrderMetaCard(order: order),
              const Gap(20),
              Text(
                'ITEMS SUMMARY'.tr,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade600,
                  letterSpacing: 0.3,
                ),
              ),
              const Gap(10),
              PastOrderServiceLineCard(order: order),
              const Gap(20),
              Text(
                'PAYMENT SUMMARY'.tr,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade600,
                  letterSpacing: 0.3,
                ),
              ),
              const Gap(10),
              PastOrderPaymentCard(order: order),
              const Gap(24),
              PastOrderDownloadReceiptButton(order: order),
              const Gap(24),
            ],
          ),
        ),
      ),
    );
  }
}
