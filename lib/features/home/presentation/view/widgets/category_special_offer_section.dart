import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/features/home/presentation/managers/home_provider.dart';
import 'package:Cleany/helper/localized_text.dart';
import 'package:Cleany/features/home/presentation/view/widgets/home_feed_shimmer.dart';
import 'package:Cleany/features/home/presentation/view/widgets/special_offer_banner_card.dart';
import 'package:Cleany/helper/locale_helper.dart';
import 'package:Cleany/helper/riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';


class CategorySpecialOfferSection extends ConsumerWidget {
  const CategorySpecialOfferSection({super.key, required this.categoryId});
 final int categoryId;


  @override
  Widget build(BuildContext context , WidgetRef ref) {

    final offersByCategory = ref.watch(fetchofferProvider(categoryId));
    final allOffersAsync = ref.watch(fetchofferProvider(0));
    return offersByCategory.customWhen(
        ref: ref,
        refreshable: fetchofferProvider(categoryId).future,
        loading: () => const HomeOffersSectionShimmer(),
        data: (offersByCate) {
          final allOffers = allOffersAsync.valueOrNull ?? const [];
          final toShow =
              offersByCate.isNotEmpty ? offersByCate : allOffers;
          if (toShow.isEmpty) {
            if (offersByCate.isEmpty && allOffersAsync.isLoading) {
              return const HomeOffersSectionShimmer();
            }
            return const SizedBox.shrink();
          }
          final title = Text(
            'Special Offers'.tr,
            style: const TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold),
          );
          final seeAll = Text(
            'See All'.tr,
            style: TextStyle(fontSize: 16, color: AppColor.backGroundColor),
          );
          return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: const BoxDecoration(color: Color(0xFFFf6f7f8)),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 16, end: 16, bottom: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [title, seeAll],
            ),
          ),
          SizedBox(
            height: 200,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              reverse: LocaleHelper.reverseHorizontalListIfNeeded(context),
              padding: const EdgeInsetsDirectional.only(start: 16, end: 16),
              itemCount: toShow.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final offer = toShow[index];
                return SpecialOfferBannerCard(
                  imageUrl: offer.imagePath ?? '',
                  badge: localizedText(
                    offer.title, offer.titleAr, context,
                  ),
                  desc: localizedText(
                    offer.description,
                    offer.descriptionAr,
                    context,
                  ),
                  isActive: offer.isActive ,
                );
              },
            ),
          ),
        ],
      ),
    );
        },
    );
  }
}
