import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/config/app_font.dart';
import 'package:Cleany/features/wallet/domain/use_cases/create_payment_link_use_case.dart';
import 'package:Cleany/features/wallet/presentation/utils/refresh_wallet_user_profile.dart';
import 'package:Cleany/features/wallet/view/payment_web_view_screen.dart';
import 'package:Cleany/main.dart';
import 'package:Cleany/ui/shared_widgets/shimmer_loader.dart';
import 'package:Cleany/ui/ui.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class FeaturedQuickAddSectionWidget extends ConsumerStatefulWidget {
  const FeaturedQuickAddSectionWidget({super.key});

  @override
  ConsumerState<FeaturedQuickAddSectionWidget> createState() =>
      _FeaturedQuickAddSectionWidgetState();
}

class _FeaturedQuickAddSectionWidgetState
    extends ConsumerState<FeaturedQuickAddSectionWidget> {
  int _selectedQuickAmountIndex = 1;
  bool _isProcessingPayment = false;

  static const List<double> _quickAmountValues = [50, 100, 200];

  Future<void> _createPaymentLink(double amount) async {
    if (_isProcessingPayment) return;
    setState(() => _isProcessingPayment = true);

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => Center(
        child: Material(
          color: Colors.transparent,
          child: ShimmerLoader(
            width: 48,
            height: 48,
            borderRadius: 12,
          ),
        ),
      ),
    );

    try {
      final result = await getIt<CreatePaymentLinkUseCase>().call(amount);
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      if (!mounted) return;

      result.fold(
        (failure) {
          UIHelper.showAlert(
            failure.message,
            type: DialogType.error,
            context: context,
          );
        },
        (session) {
          Get.to(
            () => PaymentWebViewScreen(
              paymentUrl: session.paymentUrl,
              amount: amount,
              onPaymentSuccess: () {
                Future<void> complete() async {
                  await refreshWalletUserProfile(ref);
                  if (!mounted) return;
                  Get.back();
                }

                Future.microtask(complete);
              },
            ),
          );
        },
      );
    } catch (e) {
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        UIHelper.showAlert(
          e.toString(),
          type: DialogType.error,
          context: context,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessingPayment = false);
      }
    }
  }

  void _onQuickAmountChipTapped(int index) {
    setState(() => _selectedQuickAmountIndex = index);
    final amount = _quickAmountValues[index];

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Confirm payment'.tr),
        content: Text(
          'Proceed to pay \$${amount.toStringAsFixed(0)}?'.tr,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text('No'.tr),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _createPaymentLink(amount);
            },
            child: Text(
              'Confirm'.tr,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColor.backGroundColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'QUICK ADD'.tr,
              style: AppFont.font12W600Grey2.copyWith(
                fontSize: 11,
                letterSpacing: 0.5,
              ),
            ),
            GestureDetector(
              onTap: (){},
              child: Text(
                'CUSTOM AMOUNT'.tr,
                style: AppFont.font12W600Primary.copyWith(
                  fontSize: 11,
                  letterSpacing: 0.5,
                  color: AppColor.backGroundColor,
                ),
              ),
            ),
          ],
        ),
        const Gap(12),
        Row(
          children: [
            _buildQuickAmountChip('\$50', 0),
            const Gap(12),
            _buildQuickAmountChip('\$100', 1),
            const Gap(12),
            _buildQuickAmountChip('\$200', 2),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickAmountChip(String label, int index) {
    final isSelected = _selectedQuickAmountIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: _isProcessingPayment
            ? null
            : () => _onQuickAmountChipTapped(index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColor.backGroundColor : const Color(0xFFD9D9D9),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: AppFont.font16W600Black.copyWith(
                color: isSelected ? AppColor.backGroundColor : AppColor.grey2,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
