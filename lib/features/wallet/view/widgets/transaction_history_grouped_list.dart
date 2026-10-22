import 'package:Cleany/features/wallet/data/models/wallet_transaction_model.dart';
import 'package:Cleany/features/wallet/presentation/utils/wallet_transaction_grouping.dart';
import 'package:Cleany/features/wallet/view/widgets/wallet_transaction_tile.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class TransactionHistoryGroupedList extends StatelessWidget {
  const TransactionHistoryGroupedList({
    super.key,
    required this.transactions,
  });

  final List<WalletTransactionModel> transactions;

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            'No transactions in this filter'.tr,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
        ),
      );
    }

    final groups = groupWalletTransactionsByMonth(transactions);
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        for (var gi = 0; gi < groups.length; gi++) ...[
          if (gi > 0) const Gap(8),
          Text(
            groups[gi].header,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
              letterSpacing: 0.5,
            ),
          ),
          const Gap(10),
          for (final tx in groups[gi].items) ...[
            Container(
              padding: const EdgeInsets.all(14),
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
              child: WalletTransactionTile(model: tx),
            ),
            const Gap(10),
          ],
        ],
        const Gap(24),
      ],
    );
  }
}
