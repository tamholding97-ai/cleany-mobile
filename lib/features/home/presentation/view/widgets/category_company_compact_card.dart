import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/features/home/data/models/get_category_details.dart';
import 'package:Cleany/helper/localized_text.dart';
import 'package:Cleany/features/home/presentation/view/company_details_screen.dart';
import 'package:Cleany/features/home/presentation/view/widgets/company_logo_square.dart';
import 'package:Cleany/features/home/presentation/view/widgets/company_price_book_row.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CategoryCompanyCompactCard extends StatelessWidget {
  const CategoryCompanyCompactCard({super.key, required this.company});

  final Datum company;

  void _open() => Get.to(() => CompanyDetailsScreen(companyId: company.id ?? 0));

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _open,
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          localizedText(
                            company.name, company.nameAr, context,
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
                          border: Border.all(color: const Color(0xFFfffae6)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star, size: 14, color: Color(0xFFf59e0b)),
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
                  const SizedBox(height: 6),
                  Text(
                    company.services
                            ?.take(2)
                            .map(
                              (s) => localizedText(
                                s.name, s.nameAr, context,
                              ),
                            )
                            .where((n) => n.isNotEmpty)
                            .join(', ') ??
                        '',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  CompanyPriceBookRow(
                    localizedRate: company.hourlyRate != null
                        ? localizedText(
                            company.hourlyRate,
                            company.hourlyRateAr,
                            context,
                          )
                        : '',
                    onBook: _open,
                    priceStyle: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColor.backGroundColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
