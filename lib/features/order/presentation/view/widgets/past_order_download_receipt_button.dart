import 'package:Cleany/features/order/data/models/get_order_model.dart';
import 'package:Cleany/features/order/presentation/view/widgets/past_order_receipt_plain_text.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

/// Shares a text receipt built from [Order].
///
/// When the backend exposes a PDF URL (e.g. `GET /orders/{id}/receipt`), switch
/// to [ApiService.download], save with [path_provider], then open via a viewer intent.
class PastOrderDownloadReceiptButton extends StatelessWidget {
  const PastOrderDownloadReceiptButton({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: const Color(0xFF1F2937),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () => _onTap(context),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.download_outlined,
                  color: Colors.white,
                  size: 22,
                ),
                const Gap(10),
                Text(
                  'Download Receipt'.tr,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _onTap(BuildContext context) async {
    final text = buildPastOrderReceiptPlainText(order, context);
    final id = order.id;
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: text,
          subject: id != null ? 'Cleany order ORD-$id' : 'Cleany order',
        ),
      );
    } catch (_) {
      Get.snackbar(
        'Error',
        'Could not open share sheet.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
