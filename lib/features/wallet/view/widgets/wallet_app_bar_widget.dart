import 'package:Cleany/config/app_font.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class WalletAppBarWidget extends StatelessWidget {
  const WalletAppBarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Spacer(),
            Text(
              'MY WALLET'.tr,
              style: AppFont.font16W600Black.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}