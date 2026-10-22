import 'package:Cleany/config/app_font.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class _SavedCard {
  const _SavedCard({
    required this.brand,
    required this.lastFour,
    required this.expires,
    required this.isVisa,
  });

  final String brand;
  final String lastFour;
  final String expires;
  final bool isVisa;
}

class PaymentMethodScreen extends StatefulWidget {
  const PaymentMethodScreen({
    super.key,
    required this.amount,
  });

  final double amount;

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  int _selectedCardIndex = 0;

    static const List<_SavedCard> _cards = [
    _SavedCard(
      brand: 'Visa',
      lastFour: '4242',
      expires: '12/26',
      isVisa: true,
    ),
    _SavedCard(
      brand: 'Mastercard',
      lastFour: '8812',
      expires: '09/25',
      isVisa: false,
    ),
  ];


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
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFD1D5DB),
                ),
              ),
              const Gap(6),
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: AppColor.backGroundColor,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const Gap(16),
          SizedBox(
            width: double.infinity,
            child: Material(
              color: AppColor.backGroundColor,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: (){},
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: 
                      Center(
                        child: Text(
                          'CONFIRM TOP UP - \$${widget.amount.toStringAsFixed(2)}',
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
            'Payment Method',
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
                    Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Saved Cards',
          style: AppFont.font16W700Black.copyWith(
            fontWeight: FontWeight.w700,
            color: const Color(0xFF161d31),
          ),
        ),
        Text(
          'STEP 2 OF 2',
          style: AppFont.font12W600Grey2.copyWith(
            fontSize: 11,
            letterSpacing: 0.3,
            color: const Color(0xFF6B7280),
          ),
        ),
      ],
    ),
                    const Gap(16),
                    ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _cards.length,
      itemBuilder: (context, index) {
        final card = _cards[index];
        final isSelected = _selectedCardIndex == index;
        return Padding(
          padding: EdgeInsets.only(bottom: index < _cards.length - 1 ? 12 : 0),
          child: GestureDetector(
            onTap: () => setState(() => _selectedCardIndex = index),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? AppColor.backGroundColor
                      : const Color(0xFFE5E9ED),
                  width: isSelected ? 2 : 1,
                ),
                boxShadow: [
                  if (isSelected)
                    BoxShadow(
                      color: AppColor.backGroundColor.withOpacity(0.15),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 32,
                    decoration: BoxDecoration(
                      color: card.isVisa
                          ? const Color(0xFF1A1F71)
                          : const Color(0xFFEB001B),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Center(
                      child: Text(
                        card.isVisa ? 'VISA' : 'MC',
                        style: AppFont.font10w400White.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                  const Gap(14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${card.brand} •••• ${card.lastFour}',
                          style: AppFont.font14W600Black.copyWith(
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF161d31),
                          ),
                        ),
                        const Gap(4),
                        Text(
                          'EXPIRES ${card.expires}',
                          style: AppFont.font12w400Black.copyWith(
                            fontSize: 12,
                            color: AppColor.grey2,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? AppColor.backGroundColor
                            : const Color(0xFFD1D5DB),
                        width: 2,
                      ),
                      color: isSelected
                          ? AppColor.backGroundColor
                          : Colors.transparent,
                    ),
                    child: isSelected
                        ? const Icon(
                            Icons.check,
                            size: 14,
                            color: Colors.white,
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
                    const Gap(16),
                    GestureDetector(
      onTap: (){},
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFFD1D5DB),
            width: 2,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add,
              size: 22,
              color: AppColor.grey2,
            ),
            const Gap(8),
            Text(
              'ADD NEW CARD',
              style: AppFont.font14W600Black.copyWith(
                fontWeight: FontWeight.w700,
                color: const Color(0xFF161d31),
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    ),
                    const Gap(40),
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


