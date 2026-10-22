import 'package:Cleany/config/app_color.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CheckoutPaymentMethodsWidget extends StatelessWidget {
  const CheckoutPaymentMethodsWidget({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _option(
          index: 0,
          icon: Icons.credit_card_outlined,
          title: 'Credit / Debit Card'.tr,
          subtitle: null,
          trailing: Container(
            width: 22,
            height: 22,
            decoration: const BoxDecoration(
              color: AppColor.backGroundColor,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text(
                'i',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        _option(
          index: 1,
          icon: Icons.account_balance_wallet_outlined,
          title: 'My Wallet'.tr,
          subtitle: 'Balance: AED 1,000.00'.tr,
          trailing: Icon(Icons.radio_button_unchecked,
              size: 22, color: Colors.grey.shade400),
        ),
        const SizedBox(height: 10),
        _option(
          index: 2,
          icon: Icons.payments_outlined,
          title: 'Cash on Delivery'.tr,
          subtitle: null,
          trailing: Icon(Icons.radio_button_unchecked,
              size: 22, color: Colors.grey.shade400),
        ),
      ],
    );
  }

  Widget _option({
    required int index,
    required IconData icon,
    required String title,
    String? subtitle,
    required Widget trailing,
  }) {
    final isSelected = selectedIndex == index;
    return Material(
      color: isSelected ? const Color(0xFFf5fafe) : Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => onSelect(index),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColor.backGroundColor : Colors.grey.shade300,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: isSelected ? AppColor.backGroundColor : const Color(0xFFf5fafe),
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(10),
                child: Icon(
                  icon,
                  size: 24,
                  color: isSelected ? AppColor.white : Colors.grey.shade600,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              trailing,
            ],
          ),
        ),
      ),
    );
  }
}
