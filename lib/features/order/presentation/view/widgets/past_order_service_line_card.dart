import 'package:Cleany/features/order/data/models/get_order_model.dart';
import 'package:Cleany/helper/localized_text.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

/// Single service line from [Order] (API has no per-line items).
class PastOrderServiceLineCard extends StatelessWidget {
  const PastOrderServiceLineCard({super.key, required this.order});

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
    final qtyLabel = hours != null && hours > 0
        ? 'hours_qty'.trParams({'n': '$hours'})
        : '—';
    final priceLabel = _linePriceLabel(order);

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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.local_laundry_service_outlined,
              color: Color(0xFF6B7280),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const Gap(2),
                Text(
                  qtyLabel,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          Text(
            priceLabel,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
            ),
          ),
        ],
      ),
    );
  }

  static String _linePriceLabel(Order o) {
    final unit = double.tryParse((o.unitPrice ?? '').trim());
    final h = o.hours ?? 0;
    if (unit != null && h > 0) {
      return '\$${(unit * h).toStringAsFixed(2)}';
    }
    final total = (o.totalPrice ?? '').trim();
    if (total.isNotEmpty) {
      return total.startsWith('\$') ? total : '\$$total';
    }
    return '—';
  }
}
