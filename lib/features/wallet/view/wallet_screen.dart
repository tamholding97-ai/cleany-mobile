import 'package:Cleany/core/guest_mode_guard.dart';
import 'package:Cleany/features/wallet/view/widgets/featured_balance_card_widget.dart';
import 'package:Cleany/features/wallet/view/widgets/featured_quick_add_section_widget.dart';
import 'package:Cleany/features/wallet/view/widgets/featured_recent_activity_widget.dart';
import 'package:Cleany/features/wallet/view/widgets/wallet_app_bar_widget.dart';
import 'package:Cleany/ui/shared_widgets/sign_in_required_placeholder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

class WalletScreen extends ConsumerStatefulWidget {
  const WalletScreen({super.key});

  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen> {
  @override
  Widget build(BuildContext context) {
    if (GuestModeGuard.requiresSignIn) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5F6FA),
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              const WalletAppBarWidget(),
              SliverFillRemaining(
                hasScrollBody: false,
                child: SignInRequiredPlaceholder(
                  title: 'Sign in to use your wallet'.tr,
                  message:
                      'Log in to see your balance, add funds, and full transaction history.'
                          .tr,
                  icon: Icons.account_balance_wallet_outlined,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            const WalletAppBarWidget(),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Gap(20),
                    FeaturedBalanceCardWidget(),
                    const Gap(24),
                    FeaturedQuickAddSectionWidget(),
                    // const Gap(20),
                    // FeaturedReferralWidget(),
                    const Gap(24),
                    FeaturedRecentActivityWidget(),
                    const Gap(100),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

}
