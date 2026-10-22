import 'package:Cleany/config/app_color.dart';
import 'package:flutter/material.dart';

class TransactionHistoryFilterTabs extends StatelessWidget {
  const TransactionHistoryFilterTabs({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
  });

  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Row(
        children: [
          Expanded(child: _tab(0, 'ALL')),
          const SizedBox(width: 8),
          Expanded(child: _tab(1, 'PAYMENTS')),
          const SizedBox(width: 8),
          Expanded(child: _tab(2, 'DEPOSITS')),
          const SizedBox(width: 8),
          Expanded(child: _tab(3, 'REFUNDS')),
        ],
      ),
    );
  }

  Widget _tab(int index, String label) {
    final selected = selectedIndex == index;
    return GestureDetector(
      onTap: () => onChanged(index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColor.backGroundColor : const Color(0xFFE5E9ED),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : const Color(0xFF6B7280),
          ),
        ),
      ),
    );
  }
}
