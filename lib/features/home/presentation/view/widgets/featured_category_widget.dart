import 'package:Cleany/features/home/presentation/managers/home_provider.dart' show fetchCategoriesProvider;
import 'package:Cleany/helper/localized_text.dart';
import 'package:Cleany/features/home/presentation/view/category_companies_screen.dart';
import 'package:Cleany/features/home/presentation/view/widgets/home_feed_shimmer.dart';
import 'package:Cleany/helper/riverpod.dart';
import 'package:Cleany/ui/shared_widgets/shimmer_loader.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

class FeaturedCategoryWidget extends ConsumerWidget {
   FeaturedCategoryWidget({super.key});


  @override
  Widget build(BuildContext context , WidgetRef ref) {

    final categories=ref.watch(fetchCategoriesProvider);
    return categories.customWhen(
        ref: ref,
        refreshable: fetchCategoriesProvider.future,
        loading: () => const HomeCategoriesSectionShimmer(),
        data: (categories) {
          if (categories.isEmpty) {
            return const SizedBox.shrink();
          }
          return  Container(
      decoration: BoxDecoration(
        color: Color(0xFFFf6f7f8),
        borderRadius: BorderRadius.circular(16),
       ),
      child: Column(
        children: [
          Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
         Text(
          'Categories'.tr,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        //  Text(
        //   'See All',
        //   style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColor.backGroundColor),
        // ),
      ],
        ),
      ),
      Gap(16),
       Padding(
         padding: const EdgeInsets.symmetric(horizontal: 16),
         child: GridView.builder(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 2,
                      childAspectRatio: 0.8,
                    ),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      return GestureDetector(
                        onTap: () {
                          final cat = categories[index];
                          Get.to(
                            CategoryCompaniesScreen(
                              categoryId: cat.id ?? 0,
                              categoryTitle: cat.name ?? '',
                              categoryTitleAr: cat.nameAr,
                            ),
                          );
                        },
                        child: Column(
                          spacing: 8,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.06),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: Image.network(
                                    category.image ?? '',
                                    fit: BoxFit.cover,
                                    loadingBuilder:
                                        (context, child, loadingProgress) {
                                      if (loadingProgress == null) return child;
                                      return const Center(
                                        child: ShimmerLoader(
                                          width: 80,
                                          height: 80,
                                          borderRadius: 16,
                                        ),
                                      );
                                    },
                                  )),
                            ),
                            Text(
                              () {
                                final label = localizedText(
                                  category.name,
                                  category.nameAr,
                                  context,
                                ).trim();
                                return label.isEmpty ? 'Unknown'.tr : label;
                              }(),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF06639E),
                                height: 1.2,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
       ),
//       Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 16),
//         child: GridView.builder(
//       shrinkWrap: true,
//       padding:  EdgeInsets.zero,
//       physics: const NeverScrollableScrollPhysics(),
//       itemCount: categories.length,
//       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//         crossAxisCount: 3,
//         mainAxisSpacing: 8,
//         crossAxisSpacing: 8,
//         childAspectRatio: 0.72,
//       ),
//       itemBuilder: (context, index) {
//         return GestureDetector(
//           onTap: () => Get.to(() => CategoryCompaniesScreen(
//             categoryId: categories[index].id ??0,
//             categoryTitle: categories[index].name ?? '')),
//           child: LayoutBuilder(
//           builder: (context, constraints) {
//             return Column(
//               children: [
//                  Container(
//                     width: constraints.maxWidth,
//                     height: constraints.maxWidth,
//                   decoration: BoxDecoration(
//                     color: Color(0xFFFf6f7f8),
//                     borderRadius: BorderRadius.circular(16),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.06),
//                         blurRadius: 12,
//                         offset: const Offset(0, 3),
//                         spreadRadius: 0,
//                       ),
//                     ],
//                   ),
//                   child: Center(
//                     child: Image.network(
//  categories[index].image ?? AppAssets.cat,
//   width: 86,
//   height: 86,
//   fit: BoxFit.contain,
// ),
//                   ),
//                 ),
//                  Text(
//                   categories[index].name ?? '',
//                   style: const TextStyle(
//                     color: Color(0xFF1A1A1A),
//                     fontSize: 14,
//                     fontWeight: FontWeight.w500,
//                   ),
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                   textAlign: TextAlign.center,
//                 ),
//               ],
//             );
//           },
//         ),
//         );
//       },
//         ),
//       ),
       
        ],
      ),
    );
  }); }
}