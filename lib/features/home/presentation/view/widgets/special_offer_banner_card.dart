import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/ui/shared_widgets/shimmer_loader.dart';import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

class SpecialOfferBannerCard extends StatelessWidget {
  const SpecialOfferBannerCard({
    super.key,
    required this.imageUrl,
    required this.badge,
    this.desc,
    this.isActive,
  });

  final String imageUrl;
  final String badge;
  final String? desc;
  final int? isActive;

  static const double _w = 350;
  static const double _h = 200;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _w,
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              imageUrl,
              width: _w,
              height: _h,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return ShimmerLoader(
                  width: _w,
                  height: _h,
                  borderRadius: 16,
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: _w,
                  height: _h,
                  color: AppColor.gray_3,
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    size: 48,
                    color: AppColor.grey2,
                  ),
                );
              },
            ),
          ),
          Container(
            width: _w,
            height: _h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.7),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 16,
            left: 12,
            right: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    isActive == 1 ? 'offer_activate'.tr : "Expired".tr,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Gap(8),
                            Text(
                              badge ?? '',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            SizedBox(
                              width: 240,
                              child: Text(
                                desc ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                            ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
