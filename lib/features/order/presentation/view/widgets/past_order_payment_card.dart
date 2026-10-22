import 'package:Cleany/features/order/data/models/get_order_model.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class PastOrderPaymentCard extends StatelessWidget {
  const PastOrderPaymentCard({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final unit = double.tryParse((order.unitPrice ?? '').trim());
    final h = order.hours ?? 0;
    final subtotal = (unit != null && h > 0) ? unit * h : null;
    final totalStr = _money(order.totalPrice);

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
        children: [
          if (subtotal != null) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Subtotal'.tr,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF1F2937),
                  ),
                ),
                Text(
                  '\$${subtotal.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF1F2937),
                  ),
                ),
              ],
            ),
            const Gap(12),
          ],
          if (order.discountApplied != null && order.discountApplied! > 0) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Discount'.tr,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF1F2937),
                  ),
                ),
                Text(
                  '-${order.discountApplied}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF1F2937),
                  ),
                ),
              ],
            ),
            const Gap(12),
          ],
          const Divider(height: 1),
          const Gap(12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total'.tr,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1F2937),
                ),
              ),
              Text(
                totalStr,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2676C7),
                ),
              ),
            ],
          ),
          if ((order.paymentStatus ?? '').trim().isNotEmpty) ...[
            const Gap(4),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                _localizedPaymentStatus(order.paymentStatus),
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String _localizedPaymentStatus(String? raw) {
    final s = (raw ?? '').trim().toUpperCase();
    switch (s) {
      case 'UNPAID':
        return 'payment_status_unpaid'.tr;
      case 'PAID':
        return 'payment_status_paid'.tr;
      case 'PENDING':
        return 'payment_status_pending'.tr;
      case 'FAILED':
        return 'payment_status_failed'.tr;
      case 'REFUNDED':
        return 'payment_status_refunded'.tr;
      case '':
        return '';
      default:
        final o = raw ?? '';
        final t = o.tr;
        return t == o ? o : t;
    }
  }

  static String _money(String? raw) {
    final t = (raw ?? '').trim();
    if (t.isEmpty) return '—';
    return t.startsWith('\$') ? t : '\$$t';
  }
}
