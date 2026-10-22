import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/config/app_font.dart';
import 'package:Cleany/ui/shared_widgets/shimmer_skeletons.dart';
import 'package:Cleany/features/wallet/presentation/providers/wallet_transactions_provider.dart';
import 'package:Cleany/features/wallet/view/transaction_history_screen.dart';
import 'package:Cleany/features/wallet/view/widgets/wallet_transaction_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class FeaturedRecentActivityWidget extends ConsumerWidget {
  const FeaturedRecentActivityWidget({super.key});

  static const int _previewCount = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncTx = ref.watch(walletTransactionsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'RECENT ACTIVITY'.tr,
              style: AppFont.font12W600Grey2.copyWith(
                fontSize: 11,
                letterSpacing: 0.5,
              ),
            ),
            GestureDetector(
              onTap: () => Get.to(() => const TransactionHistoryScreen()),
              child: Text(
                'FILTER'.tr,
                style: AppFont.font12W600Primary.copyWith(
                  fontSize: 11,
                  letterSpacing: 0.5,
                  color: AppColor.backGroundColor,
                ),
              ),
            ),
          ],
        ),
        const Gap(14),
        asyncTx.when(
          data: (list) {
            if (list.isEmpty) {
              return Text(
                'No recent activity'.tr,
                style: AppFont.font12w400Black.copyWith(color: AppColor.grey2),
              );
            }
            final preview = list.take(_previewCount).toList();
            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: preview.length,
              itemBuilder: (context, index) {
                final tx = preview[index];
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index < preview.length - 1 ? 10 : 0,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE5E9ED)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: WalletTransactionTile(model: tx, compact: true),
                  ),
                );
              },
            );
          },
          loading: () => Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: List.generate(
                4,
                (i) => Padding(
                  padding: EdgeInsets.only(bottom: i < 3 ? 10 : 0),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColor.shipmentTileColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColor.gray_3),
                    ),
                    child: const ShimmerListTile(lineCount: 3),
                  ),
                ),
              ),
            ),
          ),
          error: (e, _) => Text(
            e.toString(),
            style: AppFont.font12w400Black.copyWith(color: AppColor.grey2),
          ),
        ),
      ],
    );
  }
}
