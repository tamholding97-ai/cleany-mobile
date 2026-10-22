import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/ui/shared_widgets/shimmer_loader.dart';
import 'package:Cleany/config/app_font.dart';
import 'package:Cleany/features/wallet/domain/use_cases/create_payment_link_use_case.dart';
import 'package:Cleany/features/wallet/presentation/utils/refresh_wallet_user_profile.dart';
import 'package:Cleany/features/wallet/view/payment_web_view_screen.dart';
import 'package:Cleany/main.dart';
import 'package:Cleany/ui/ui.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class EnterAmountScreen extends ConsumerStatefulWidget {
  const EnterAmountScreen({super.key});

  @override
  ConsumerState<EnterAmountScreen> createState() => _EnterAmountScreenState();
}

class _EnterAmountScreenState extends ConsumerState<EnterAmountScreen> {
  int _amount = 90;
  bool _isCreatingPaymentLink = false;
  static const List<int> _quickAmounts = [20, 50, 100, 200];

  void _onQuickAmountTap(int amount) {
    setState(() => _amount = amount);
  }

  void _increaseAmount() {
    setState(() => _amount += 1);
  }

  void _decreaseAmount() {
    if (_amount > 1) setState(() => _amount -= 1);
  }

  double get _currentAmount => _amount.toDouble();

  Future<void> _onSelectPayment() async {
    if (_isCreatingPaymentLink) return;
    final amount = _currentAmount;
    setState(() => _isCreatingPaymentLink = true);
    try {
      final result = await getIt<CreatePaymentLinkUseCase>().call(amount);
      result.fold(
        (failure) {
          UIHelper.showAlert(
            failure.message,
            type: DialogType.error,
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
                  Get.close(2);
                }

                Future.microtask(complete);
              },
            ),
          );
        },
      );
    } catch (e) {
      UIHelper.showAlert(
        e.toString(),
        type: DialogType.error,
      );
    } finally {
      if (mounted) {
        setState(() => _isCreatingPaymentLink = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: Container(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 16,
          bottom: MediaQuery.of(context).padding.bottom + 16,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColor.backGroundColor,
                    shape: BoxShape.circle,
                  ),
                ),
                // const Gap(6),
                // Container(
                //   width: 6,
                //   height: 6,
                //   decoration: BoxDecoration(
                //     shape: BoxShape.circle,
                //     border:
                //         Border.all(color: const Color(0xFFD1D5DB), width: 1.5),
                //   ),
                // ),
              ],
            ),
            const Gap(16),
            SizedBox(
              width: double.infinity,
              child: Material(
                color: AppColor.backGroundColor,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: _isCreatingPaymentLink ? null : _onSelectPayment,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Center(
                      child: _isCreatingPaymentLink
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: AccentButtonShimmerLoader(size: 22),
                            )
                          : Text(
                              'SELECT PAYMENT - \$${_currentAmount.toStringAsFixed(2)}',
                              style: AppFont.font14W600White.copyWith(
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE5E9ED),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new,
                        size: 18,
                        color: Color(0xFF161d31),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Enter Amount',
                    style: AppFont.font18W700Black.copyWith(
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF161d31),
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Gap(24),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'HOW MUCH TO TOP UP?',
                          style: AppFont.font12W600Grey2.copyWith(
                            fontSize: 11,
                            letterSpacing: 0.5,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                        const Gap(12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '\$ ',
                              style: AppFont.font24w600Black.copyWith(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                color: AppColor.backGroundColor,
                              ),
                            ),
                            Text(
                              '$_amount',
                              style: AppFont.font24w600Black.copyWith(
                                fontSize: 36,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF161d31),
                              ),
                            ),
                            const Gap(12),
                            Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFF0F4F8).withValues(alpha: 0.4),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap: _increaseAmount,
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(8),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 6,
                                        ),
                                        child: Icon(
                                          Icons.arrow_drop_up,
                                          size: 28,
                                          color: AppColor.grey2,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap: _decreaseAmount,
                                      borderRadius: const BorderRadius.vertical(
                                        bottom: Radius.circular(8),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 6,
                                        ),
                                        child: Icon(
                                          Icons.arrow_drop_down,
                                          size: 28,
                                          color: AppColor.grey2,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const Gap(24),
                    Row(
                      children: _quickAmounts.map((amount) {
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                                right: amount != _quickAmounts.last ? 10 : 0),
                            child: Material(
                              color: const Color(0xFFE5E9ED),
                              borderRadius: BorderRadius.circular(12),
                              child: InkWell(
                                onTap: () => _onQuickAmountTap(amount),
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                  child: Center(
                                    child: Text(
                                      '+\$$amount',
                                      style: AppFont.font14W600Black.copyWith(
                                        color: const Color(0xFF4B5563),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const Gap(24),
                    // Container(
                    //   width: double.infinity,
                    //   padding: const EdgeInsets.all(16),
                    //   decoration: BoxDecoration(
                    //     color: const Color(0xFFEFF6FC),
                    //     borderRadius: BorderRadius.circular(12),
                    //     border: Border.all(
                    //         color: const Color(0xFFDBEAFE).withOpacity(0.5)),
                    //   ),
                    //   child: Row(
                    //     crossAxisAlignment: CrossAxisAlignment.start,
                    //     children: [
                    //       Container(
                    //         width: 28,
                    //         height: 28,
                    //         decoration: BoxDecoration(
                    //           color: AppColor.backGroundColor.withOpacity(0.2),
                    //           shape: BoxShape.circle,
                    //         ),
                    //         child: Center(
                    //           child: Text(
                    //             'i',
                    //             style: AppFont.font14W600Black.copyWith(
                    //               fontSize: 14,
                    //               fontWeight: FontWeight.w700,
                    //               color: AppColor.backGroundColor,
                    //             ),
                    //           ),
                    //         ),
                    //       ),
                    //       const Gap(12),
                    //       Expanded(
                    //         child: Column(
                    //           crossAxisAlignment: CrossAxisAlignment.start,
                    //           children: [
                    //             Text(
                    //               'Wallet Bonus',
                    //               style: AppFont.font14W600Black.copyWith(
                    //                 fontWeight: FontWeight.w700,
                    //                 color: const Color(0xFF161d31),
                    //               ),
                    //             ),
                    //             const Gap(4),
                    //             Text(
                    //               'Add \$100 or more to get a 5% extra bonus instantly.',
                    //               style: AppFont.font13W400Black.copyWith(
                    //                 fontSize: 13,
                    //                 color: const Color(0xFF4B5563),
                    //                 fontWeight: FontWeight.w400,
                    //               ),
                    //             ),
                    //           ],
                    //         ),
                    //       ),
                    //     ],
                    //   ),
                    // ),
                 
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
