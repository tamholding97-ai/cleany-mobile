import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/core/guest_mode_guard.dart';
import 'package:Cleany/features/wallet/data/models/wallet_transaction_model.dart';
import 'package:Cleany/features/wallet/presentation/providers/wallet_transactions_provider.dart';
import 'package:Cleany/features/wallet/view/widgets/transaction_history_filter_tabs.dart';
import 'package:Cleany/features/wallet/view/widgets/transaction_history_grouped_list.dart';
import 'package:Cleany/ui/shared_widgets/shimmer_skeletons.dart';
import 'package:Cleany/ui/shared_widgets/sign_in_required_placeholder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';

class TransactionHistoryScreen extends ConsumerStatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  ConsumerState<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState
    extends ConsumerState<TransactionHistoryScreen> {
  int _selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    if (GuestModeGuard.requiresSignIn) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5F6FA),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          leading: IconButton(
            onPressed: () => Get.back(),
            icon: const Icon(Icons.arrow_back_ios_new,
                size: 20, color: Color(0xFF1F2937)),
          ),
          title: Text(
            'Transaction History'.tr,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1F2937),
            ),
          ),
          centerTitle: true,
        ),
        body: Center(
          child: SignInRequiredPlaceholder(
            title: 'Sign in for transactions'.tr,
            message:
                'Your transaction history is available after you log in.'.tr,
            icon: Icons.history,
          ),
        ),
      );
    }

    final asyncTx = ref.watch(walletTransactionsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.arrow_back_ios_new,
              size: 20, color: Color(0xFF1F2937)),
        ),
        title: Text(
          'Transaction History'.tr,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1F2937),
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () =>
                ref.invalidate(walletTransactionsProvider),
            icon: Icon(Icons.refresh, size: 24, color: AppColor.backGroundColor),
          ),
        ],
      ),
      body: Column(
        children: [
          TransactionHistoryFilterTabs(
            selectedIndex: _selectedTabIndex,
            onChanged: (i) => setState(() => _selectedTabIndex = i),
          ),
          Expanded(
            child: asyncTx.when(
              data: (list) {
                final filtered =
                    list.forTabIndex(_selectedTabIndex);
                return TransactionHistoryGroupedList(
                  transactions: filtered,
                );
              },
              loading: () => const DefaultAsyncLoadingShimmer(),
              error: (e, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: SignInRequiredPlaceholder(
                    title: 'Could not load transactions'.tr,
                    message:
                        'Please sign in again or check your connection.'.tr,
                    icon: Icons.error_outline,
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
