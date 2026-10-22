import 'package:Cleany/config/app_color.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class CheckoutBookingFormSummaryHeader extends StatelessWidget {
  const CheckoutBookingFormSummaryHeader({
    super.key,
    required this.bookingDate,
    required this.slotLabel,
  });

  final DateTime bookingDate;
  final String slotLabel;

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('EEEE, MMM d, yyyy').format(bookingDate);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.calendar_today_outlined,
                size: 18, color: AppColor.backGroundColor),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                dateStr,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1F2937),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          '${'Service'.tr}: $slotLabel',
          style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
        ),
      ],
    );
  }
}
