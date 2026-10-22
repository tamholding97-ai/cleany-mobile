import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/config/app_font.dart';
import 'package:Cleany/core/guest_mode_guard.dart';
import 'package:Cleany/features/home/data/models/company_model.dart' as company_model;
import 'package:Cleany/features/home/data/models/get_category_details.dart';
import 'package:Cleany/features/home/presentation/managers/home_provider.dart';
import 'package:Cleany/features/home/presentation/view/category_company_search_screen.dart';
import 'package:Cleany/features/home/presentation/view/service_selection_screen.dart';
import 'package:Cleany/features/home/presentation/view/widgets/category_special_offer_section.dart';
import 'package:Cleany/features/home/presentation/view/widgets/company_logo_square.dart';
import 'package:Cleany/features/home/presentation/view/widgets/company_price_book_row.dart';
import 'package:Cleany/features/home/presentation/view/widgets/specialty_bullet_rows.dart';
import 'package:Cleany/helper/riverpod.dart';
import 'package:Cleany/ui/shared_widgets/error_widget.dart';
import 'package:Cleany/ui/shared_widgets/shimmer_skeletons.dart';
import 'package:Cleany/helper/localized_text.dart';
import 'package:Cleany/ui/shared_widgets/scaffold_back_ground.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

class CategoryCompaniesScreen extends ConsumerWidget {
  const CategoryCompaniesScreen({
    super.key,
    required this.categoryTitle,
    this.categoryTitleAr,
    required this.categoryId,
  });

  /// Primary category label (often English from API).
  final String categoryTitle;
  /// Arabic category name when provided by the API / parent.
  final String? categoryTitleAr;
  final int categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncDetails = ref.watch(
      fetchCategoryDetailsProvider(
        CategoryDetailsQuery(categoryId: categoryId),
      ),
    );

    return ScaffoldSliversBackGround(
      slivers: [
        const SliverGap(20),
        SliverToBoxAdapter(
          child: InkWell(
            onTap: () => Get.to(
              () => CategoryCompanySearchScreen(
                categoryId: categoryId,
                categoryTitle: categoryTitle,
                categoryTitleAr: categoryTitleAr,
              ),
            ),
            child: Container(
              height: 50,
              width: MediaQuery.of(context).size.width,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFf8fafc),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: const Color(0xFF2676c7).withValues(alpha: 0.1)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    const Icon(CupertinoIcons.search, color: Colors.grey),
                    const Gap(12),
                    Text(
                      'Search'.tr,
                      style: AppFont.font16W600NearlyWhite
                          .copyWith(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SliverGap(20),
         SliverToBoxAdapter(child: CategorySpecialOfferSection(categoryId: categoryId)),
        const SliverGap(20),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(left: 16, right: 16),
            child: Text(
              () {
                final t = localizedText(
                  categoryTitle,
                  categoryTitleAr,
                  context,
                ).trim();
                return t.isEmpty ? 'Companies'.tr : t;
              }(),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        asyncDetails.customWhen(
          ref: ref,
          refreshable: fetchCategoryDetailsProvider(
            CategoryDetailsQuery(categoryId: categoryId),
          ).future,
          loading: () => const SliverFillRemaining(
            hasScrollBody: true,
            child: DefaultAsyncLoadingShimmer(),
          ),
          error: (err, st) => SliverFillRemaining(
            hasScrollBody: false,
            child: CustomErrorWidget(
              object: err,
              stackTrace: st,
              onRetry: () async {
                ref.invalidate(
                  fetchCategoryDetailsProvider(
                    CategoryDetailsQuery(categoryId: categoryId),
                  ),
                );
              },
            ),
          ),
          data: (details) {
            final companies = details.data ?? [];
            if (companies.isEmpty) {
              return SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      'No companies in this category yet.'.tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ),
                ),
              );
            }
            final n = companies.length;
            final childCount = n == 0 ? 0 : 2 * n - 1;
            return SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (index.isOdd) {
                      return const SizedBox(height: 12);
                    }
                    final company = companies[index ~/ 2];
                    return GestureDetector(
                      onTap: () {},
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 12,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CompanyLogoSquare(imagePath: company.logo),
                            const SizedBox(width: 14),
                            Expanded(
                              child: SizedBox(
                                width: double.infinity,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            localizedText(
                                              company.name,
                                              company.nameAr,
                                              context,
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
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFfffbeb),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            border: Border.all(
                                                color: const Color(0xFFfffae6),
                                                width: 1),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.star,
                                                  size: 14,
                                                  color: Color(0xFFf59e0b)),
                                              const SizedBox(width: 4),
                                              Text(
                                                () {
                                                  final r = localizedText(
                                                    company.rating,
                                                    company.ratingAr,
                                                    context,
                                                  );
                                                  return r.isEmpty ? '—' : r;
                                                }(),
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
                                    ...() {
                                      final d = localizedText(
                                        company.description,
                                        company.descriptionAr,
                                        context,
                                      ).trim();
                                      if (d.isEmpty) return <Widget>[];
                                      return [
                                        const SizedBox(height: 4),
                                        Text(
                                          d,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF6B7280),
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ];
                                    }(),
                                    const SizedBox(height: 6),
                                    Text(
                                      _datumServicesPreview(company, context),
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF6B7280)),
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
                                      company.specialties,
                                      context,
                                      (s) => s.name,
                                      (s) => s.nameAr,
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
            children: [
               Icon(Icons.access_time, size: 14, color: Colors.grey.shade600),
                                const SizedBox(width: 4),
                                Text(
                                  'Next 30 Min'.tr,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                               if (company.freeDelivery == 1) ...[
                                const SizedBox(width: 12),
              Icon(Icons.local_shipping_outlined, size: 14, color: AppColor.backGroundColor),
              const SizedBox(width: 4),
              Expanded(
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
                               ]
            ],
          ),
                                    CompanyPriceBookRow(
                                      localizedRate: company.hourlyRate != null
                                          ? localizedText(
                                              company.hourlyRate,
                                              company.hourlyRateAr,
                                              context,
                                            )
                                          : '',
                                      onBook: () {
                                        if (GuestModeGuard.blockIfNeedsSignIn(
                                          context,
                                          message:
                                              'Please log in to book a service.'
                                                  .tr,
                                        )) {
                                          return;
                                        }
                                        Get.to(
                                          () => ServiceSelectionScreen(
                                            services:
                                                _bookingServicesFromDatum(
                                              company,
                                            ),
                                            companyId: company.id ?? 0,
                                          ),
                                        );
                                      },
                                      priceStyle: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: AppColor.backGroundColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  childCount: childCount,
                ),
              ),
            );
          },
        ),
        const SliverGap(44),
      ],
    );
  }
}

List<company_model.Service> _bookingServicesFromDatum(Datum d) {
  return (d.services ?? const <Service>[])
      .map(
        (s) => company_model.Service(
          id: s.id,
          name: s.name,
          nameAr: s.nameAr,
          standardBags: s.standardBags,
          standardBagsAr: s.standardBagsAr,
        ),
      )
      .toList();
}

String _datumServicesPreview(Datum company, BuildContext context) {
  final services = company.services;
  if (services == null || services.isEmpty) return '';
  return services
      .take(2)
      .map((s) => localizedText(s.name, s.nameAr, context))
      .where((n) => n.trim().isNotEmpty)
      .join(', ');
}

