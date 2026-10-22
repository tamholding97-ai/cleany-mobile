import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/core/guest_mode_guard.dart';
import 'package:Cleany/features/home/data/models/company_model.dart';
import 'package:Cleany/features/home/presentation/managers/home_provider.dart';
import 'package:Cleany/helper/localized_text.dart';
import 'package:Cleany/features/home/presentation/view/company_details_screen.dart';
import 'package:Cleany/features/home/presentation/view/service_selection_screen.dart';
import 'package:Cleany/features/home/presentation/view/widgets/company_price_book_row.dart';
import 'package:Cleany/features/home/presentation/view/widgets/home_feed_shimmer.dart';
import 'package:Cleany/features/home/presentation/view/widgets/specialty_bullet_rows.dart';
import 'package:Cleany/helper/riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

class FeaturedCompanyWidget extends ConsumerWidget {
  FeaturedCompanyWidget({super.key});


  @override
  Widget build(BuildContext context, WidgetRef ref) {

    final companies=ref.watch(fetchCompaniesProvider);
    return Container(
      color: const Color(0xFFF5F6FA),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: companies.customWhen(
        ref: ref,
        refreshable: fetchCompaniesProvider.future,
        loading: () => const HomeCompaniesSectionShimmer(),
        data: (companiesList) {
          if (companiesList.isEmpty) {
            return const SizedBox.shrink();
          }
          return  Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Featured Companies'.tr,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          Gap(14),
          ListView.separated(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: companiesList.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final c = companiesList[index];
              return GestureDetector(
                onTap: (){
                  // Get.to(() => CompanyDetailsScreen(
                  //        companyId: c.id ?? 0));  
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 12,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          c.logo??'',
                          width: 90,
                          height: 90,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 90,
                            height: 90,
                            color: const Color(0xFFE5E7EB),
                            child: const Icon(Icons.store, size: 40, color: Colors.grey),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    localizedText(
                                      c.name, c.nameAr, context,
                                    ),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF1F2937),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFfffbeb),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: const Color(0xFFfffae6), width: 1),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.star, size: 14, color: Color(0xFFf59e0b)),
                                      const SizedBox(width: 4),
                                      Text(
                                        localizedText(
                                          c.rating, c.ratingAr, context,
                                        ),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFFf59e0b),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              c.services
                                      ?.take(2)
                                      .map(
                                        (s) => localizedText(
                                          s.name, s.nameAr, context,
                                        ),
                                      )
                                      .where((n) => n.isNotEmpty)
                                      .join(', ') ??
                                  '',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF6B7280),
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                            const Divider(
                              height: 1,
                              thickness: 1,
                              color: Color(0xFFE5E7EB),
                            ),
                            const SizedBox(height: 10),
                            ...specialtyBulletRows<Specialty>(
                              c.specialties,
                              context,
                              (s) => s.name,
                              (s) => s.nameAr,
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(
                                  Icons.access_time,
                                  size: 14,
                                  color: Colors.grey.shade600,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Next 30 Min'.tr,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                if (c.freeDelivery == 1) ...[
                                  const SizedBox(width: 12),
                                  Icon(
                                    Icons.local_shipping_outlined,
                                    size: 14,
                                    color: AppColor.backGroundColor,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      'FREE DELIVERY'.tr,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColor.backGroundColor,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            
                            const SizedBox(height: 14),
                            CompanyPriceBookRow(
                              localizedRate: localizedText(
                                c.price,
                                c.priceAr,
                                context,
                              ),
                              onBook: () {
                                if (GuestModeGuard.blockIfNeedsSignIn(
                                  context,
                                  message: 'Please log in to book a service.'
                                      .tr,
                                )) {
                                  return;
                                }
                                Get.to(
                                  () => ServiceSelectionScreen(
                                    services: c.services ?? [],
                                    companyId: c.id ?? 0,
                                    maxStaff: c.maxStaff,
                                    priceStaff: c.priceStaff,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      );
  }));
  }
}

/// Bulleted specialty lines (grey dot + text), max two items — matches list-card style.
