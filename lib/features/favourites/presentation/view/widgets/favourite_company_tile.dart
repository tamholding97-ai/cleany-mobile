import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/features/favourites/data/models/favourite_company_model.dart';
import 'package:Cleany/helper/localized_text.dart';
import 'package:Cleany/features/home/presentation/view/company_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FavouriteCompanyTile extends StatelessWidget {
  const FavouriteCompanyTile({super.key, required this.company});

  final FavouriteCompany company;

  @override
  Widget build(BuildContext context) {
    final id = company.id ?? 0;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: id == 0 ? null : () => Get.to(() => CompanyDetailsScreen(companyId: id)),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 72,
                  height: 72,
                  child: Image.network(
                    company.logo ?? '',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: const Color(0xFFE5E7EB),
                      child: const Icon(Icons.store, color: Colors.grey),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localizedText(
                        company.name,
                        company.nameAr,
                        context,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (localizedText(
                      company.address,
                      company.addressAr,
                      context,
                    ).trim().isNotEmpty)
                      Text(
                        localizedText(
                          company.address,
                          company.addressAr,
                          context,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 16, color: Color(0xFFf59e0b)),
                        const SizedBox(width: 4),
                        Text(
                          () {
                            final r = localizedText(
                              company.rating,
                              company.ratingAr,
                              context,
                            );
                            return r.trim().isEmpty ? '—' : r;
                          }(),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        if (company.isVerified == 1) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFecf5fd),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'VERIFIED'.tr,
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                color: AppColor.backGroundColor,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey.shade400),
            ],
          ),
        ),
      ),
    );
  }
}
