import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/config/app_font.dart';
import 'package:Cleany/features/wallet/data/models/wallet_transaction_model.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

/// Row used on wallet home (compact) and history (with status line).
class WalletTransactionTile extends StatelessWidget {
  const WalletTransactionTile({
    super.key,
    required this.model,
    this.compact = false,
  });

  final WalletTransactionModel model;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final icon = model.isCredit
        ? (Directionality.of(context) == TextDirection.rtl
            ? Icons.south_east
            : Icons.south_west)
        : (Directionality.of(context) == TextDirection.rtl
            ? Icons.north_west
            : Icons.north_east);
    final iconBg =
        model.isCredit ? const Color(0xFFE8F5E9) : const Color(0xFFE5E9ED);
    final iconColor = model.isCredit ? AppColor.green1 : AppColor.grey2;

    if (compact) {
      return Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const Gap(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  model.displayTitleLocalized,
                  style: AppFont.font14W600Black.copyWith(
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF161d31),
                  ),
                ),
                const Gap(2),
                Text(
                  model.subtitleLine1Localized,
                  style: AppFont.font12w400Black.copyWith(
                    fontSize: 12,
                    color: AppColor.grey2,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          Text(
            model.formattedSignedAmount(),
            style: AppFont.font14W600Black.copyWith(
              color: model.isCredit ? AppColor.green1 : const Color(0xFF161d31),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                model.displayTitleLocalized,
                style: AppFont.font14W600Black.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1F2937),
                ),
              ),
              const Gap(2),
              Text(
                model.subtitleLine1Localized,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              model.formattedSignedAmount(),
              style: AppFont.font14W600Black.copyWith(
                fontWeight: FontWeight.w700,
                color: model.isCredit ? AppColor.green1 : const Color(0xFF1F2937),
              ),
            ),
            const Gap(2),
            Text(
              model.statusDisplayLocalized,
              style: TextStyle(
                fontSize: 11,
                color: _statusColor(model.status),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  static Color _statusColor(String? status) {
    final s = status?.toLowerCase() ?? '';
    if (s == 'success' || s == 'completed') return AppColor.green1;
    if (s == 'pending' || s == 'processing') return AppColor.backGroundColor;
    if (s == 'failed' || s == 'cancelled') return Colors.red.shade700;
    return AppColor.grey2;
  }
}
