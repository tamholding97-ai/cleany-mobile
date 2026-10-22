import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/config/app_font.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class FeaturedReferralWidget extends StatelessWidget {
  const FeaturedReferralWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F4F8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E9ED)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              Icons.card_giftcard_outlined,
              size: 24,
              color: AppColor.backGroundColor,
            ),
          ),
          const Gap(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Refer a Friend & Earn \$10 Bonus',
                  style: AppFont.font14W600Black.copyWith(
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF161d31),
                  ),
                ),
                const Gap(4),
                Text(
                  'INVITE FRIENDS TO JOIN OUR SERVICE',
                  style: AppFont.font10w400Black.copyWith(
                    fontSize: 10,
                    color: AppColor.grey2,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: (){},
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'SHARE NOW',
                  style: AppFont.font12W600Primary.copyWith(
                    fontSize: 11,
                    color: AppColor.backGroundColor,
                    letterSpacing: 0.5,
                  ),
                ),
                const Gap(4),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 12,
                  color: AppColor.backGroundColor,
                ),
              ],
            ),
          ),
        ],
      ),
    );
 ;
  }
}