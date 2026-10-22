import 'package:Cleany/config/app_font.dart';
import 'package:Cleany/core/service/auth_service.dart';
import 'package:Cleany/core/service/local_data_manager.dart';
import 'package:Cleany/features/wallet/presentation/utils/refresh_wallet_user_profile.dart';
import 'package:Cleany/features/wallet/view/enter_amount_screen.dart';
import 'package:Cleany/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

/// Formats [UserModel.balance] for the card (prefix `$` if missing).
String balanceDisplayString(UserModel? user) {
  final raw = user?.balance?.trim();
  if (raw == null || raw.isEmpty) return '\$0';
  if (raw.startsWith(r'$')) return raw;
  return '\$$raw';
}

class FeaturedBalanceCardWidget extends ConsumerWidget {
  const FeaturedBalanceCardWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider) ?? dataManager.getUser();
    final balance = balanceDisplayString(user);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF233752),
            Color(0xFF397bbd),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColor.backGroundColor.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'AVAILABLE BALANCE'.tr,
            style: AppFont.font12W600White.copyWith(
              color: Colors.white.withOpacity(0.85),
              fontSize: 11,
              letterSpacing: 0.8,
            ),
          ),
          const Gap(8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    balance.substring(0, 1),
                    style: AppFont.font24w600White.copyWith(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    balance.substring(1),
                    style: AppFont.font24w600White.copyWith(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2)
                  ,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.5),
                ),
                child: Icon(
                  Icons.account_balance_wallet_outlined,
                  color: Colors.white.withOpacity(0.9),
                  size: 36,
                ),
              ),
            ],
          ),
          const Gap(20),
          Center(
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: () {
                  Get.to(() => const EnterAmountScreen())
                      ?.then((_) => refreshWalletUserProfile(ref));
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add, size: 20, color: AppColor.black),
                      const Gap(8),
                      Text(
                        'Top Up Balance'.tr,
                        style: AppFont.font14W600Black.copyWith(
                          color: AppColor.black,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}