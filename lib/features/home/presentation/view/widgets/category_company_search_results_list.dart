import 'package:Cleany/features/home/data/models/get_category_details.dart';
import 'package:Cleany/features/home/presentation/managers/home_provider.dart';
import 'package:Cleany/features/home/presentation/view/widgets/category_company_compact_card.dart';
import 'package:Cleany/helper/riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';

class CategoryCompanySearchResultsList extends ConsumerWidget {
  const CategoryCompanySearchResultsList({
    super.key,
    required this.categoryId,
    required this.query,
  });

  final int categoryId;
  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = query.trim();
    if (q.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Search companies in this category'.tr,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey.shade600,
            ),
          ),
        ),
      );
    }

    final key = CategoryDetailsQuery(categoryId: categoryId, search: q);
    final async = ref.watch(fetchCategoryDetailsProvider(key));
    return async.customWhen(
      ref: ref,
      refreshable: fetchCategoryDetailsProvider(key).future,
      data: (GetCategoryDetails details) {
        final companies = details.data ?? [];
        if (companies.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'No companies found'.tr,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: companies.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            return CategoryCompanyCompactCard(company: companies[index]);
          },
        );
      },
    );
  }
}
