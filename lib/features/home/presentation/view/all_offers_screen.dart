import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/config/app_font.dart';
import 'package:Cleany/features/home/data/models/get_offer_model.dart';
import 'package:Cleany/helper/localized_text.dart';
import 'package:Cleany/features/home/presentation/managers/home_provider.dart';
import 'package:Cleany/features/home/presentation/view/company_details_screen.dart';
import 'package:Cleany/helper/riverpod.dart';
import 'package:Cleany/ui/shared_widgets/shimmer_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

/// Full list of home offers/banners (`categoryId` 0 matches [FeaturedBannerWidget]).
class AllOffersScreen extends ConsumerWidget {
  const AllOffersScreen({super.key});

  static const int _homeCategoryId = 0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offersAsync = ref.watch(fetchofferProvider(_homeCategoryId));
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F8),
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: Colors.black26,
        surfaceTintColor: Colors.transparent,
        backgroundColor: AppColor.white,
        foregroundColor: AppColor.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Offers & Discounts'.tr,
          style: AppFont.font18W700Black,
        ),
        centerTitle: true,
      ),
      body: offersAsync.customWhen(
        ref: ref,
        refreshable: fetchofferProvider(_homeCategoryId).future,
        loading: () => ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          itemCount: 5,
          separatorBuilder: (_, __) => const Gap(16),
          itemBuilder: (_, __) => const ShimmerLoader(
            width: double.infinity,
            height: 200,
            borderRadius: 16,
          ),
        ),
        data: (offers) {
          if (offers.isEmpty) {
            return Center(
              child: Text(
                'No offers yet'.tr,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade700,
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            itemCount: offers.length,
            separatorBuilder: (_, __) => const Gap(16),
            itemBuilder: (context, index) {
              final offer = offers[index];
              return _OfferBannerCard(offer: offer);
            },
          );
        },
      ),
    );
  }
}

class _OfferBannerCard extends StatelessWidget {
  const _OfferBannerCard({required this.offer});

  final GetOfferModel offer;

  @override
  Widget build(BuildContext context) {
    final companyId = offer.companyId;
    final canOpenCompany = companyId != null && companyId > 0;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: canOpenCompany
            ? () => Get.to(() => CompanyDetailsScreen(companyId: companyId))
            : null,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          height: 200,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  offer.imagePath ?? '',
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const ShimmerLoader(
                      width: double.infinity,
                      height: 200,
                      borderRadius: 16,
                    );
                  },
                  errorBuilder: (_, __, ___) => Container(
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: (offer.isActive == 1)
                          ? Text(
                              'Activate'.tr,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          : Text(
                              'Expired'.tr,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                    const Gap(8),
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
                    Text(
                      localizedText(
                        offer.description,
                        offer.descriptionAr,
                        context,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
