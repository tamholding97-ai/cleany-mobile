import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Shown when orders API returns no current order or no past orders.
/// [message] is English copy; use GetX translations to localize (same string as key).
class OrderEmptyPlaceholder extends StatelessWidget {
  const OrderEmptyPlaceholder({
    super.key,
    required this.message,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      child: Center(
        child: Text(
          message.tr,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            height: 1.45,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
