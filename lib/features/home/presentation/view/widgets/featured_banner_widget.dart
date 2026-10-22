import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/features/home/presentation/managers/home_provider.dart';
import 'package:Cleany/helper/localized_text.dart';
import 'package:Cleany/features/home/presentation/view/all_offers_screen.dart';
import 'package:Cleany/features/home/presentation/view/widgets/home_feed_shimmer.dart';
import 'package:Cleany/features/home/presentation/view/widgets/featured_category_widget.dart';
import 'package:Cleany/features/home/presentation/view/widgets/featured_company_widget.dart';
import 'package:Cleany/helper/locale_helper.dart';
import 'package:Cleany/helper/riverpod.dart';
import 'package:Cleany/ui/shared_widgets/shimmer_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class FeaturedBannerWidget extends ConsumerWidget {
   FeaturedBannerWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    final offers= ref.watch(fetchofferProvider(0));
    return Container(
      decoration: BoxDecoration(
        color: Color(0xFFFf6f7f8),
     
       ),
       padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          offers.customWhen(
        ref: ref,
        refreshable: fetchofferProvider(0).future,
        loading: () => const HomeOffersSectionShimmer(),
        data: (offers) {
          if (offers.isEmpty) {
            return const SizedBox.shrink();
          }
          final title = Text(
            "Offers & Discounts".tr,
            style: const TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold),
          );
          final seeAll = InkWell(
            onTap: () => Get.to(() => const AllOffersScreen()),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
              child: Text(
                'See All'.tr,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColor.backGroundColor,
                ),
              ),
            ),
          );
          return  Column(
            children: [
              Padding(
            padding: const EdgeInsetsDirectional.only(start: 16, end: 16, bottom: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              // Do not manually swap for RTL: [Row] places first child at [start]
              // (right in RTL, left in LTR), which matches title / See All placement.
              children: [title, seeAll],
            ),
          ),
        
              SizedBox(
                height: 200,
                child: ListView.separated(
              scrollDirection: Axis.horizontal,
              reverse: LocaleHelper.reverseHorizontalListIfNeeded(context),
              padding: const EdgeInsetsDirectional.only(start: 16, end: 16),
              itemCount: offers.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final offer = offers[index];
                return SizedBox(
                  width: 310,
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.network(
                          offer.imagePath??'',
                          width: 310,
                          height: 200,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return ShimmerLoader(
                              width: 310,
                              height: 200,
                              borderRadius: 16,
                            );
                          },
                          errorBuilder: (_, __, ___) => Container(
                            width: 310,
                            height: 200,
                            color: const Color(0xFFE5E7EB),
                            child: const Icon(
                              Icons.image_not_supported_outlined,
                              size: 48,
                              color: Color(0xFF9CA3AF),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        width: 310,
                        height: 200,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.7),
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
                          child:  (offer.isActive ==1) ?Text(
                            'offer_activate'.tr,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ): Text(
                            "Expired".tr,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Gap(8),
                            Text(
                              localizedText(
                                offer.title, offer.titleAr, context,
                              ),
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
                                localizedText(
                                  offer.description,
                                  offer.descriptionAr,
                                  context,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white70,
                                fontSize: 13,
                              ),),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
                ),
              ),
             Gap(30),

            ],
          );
             }), 
          //  Gap(30),
          FeaturedCategoryWidget(),
          Gap(30),
          FeaturedCompanyWidget()
        ],
      ),
    );
  }
}