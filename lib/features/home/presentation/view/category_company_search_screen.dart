import 'dart:async';

import 'package:Cleany/config/app_font.dart';
import 'package:Cleany/features/home/presentation/view/widgets/category_company_search_results_list.dart';
import 'package:Cleany/helper/localized_text.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class CategoryCompanySearchScreen extends ConsumerStatefulWidget {
  const CategoryCompanySearchScreen({
    super.key,
    required this.categoryId,
    required this.categoryTitle,
    this.categoryTitleAr,
  });

  final int categoryId;
  final String categoryTitle;
  final String? categoryTitleAr;

  @override
  ConsumerState<CategoryCompanySearchScreen> createState() =>
      _CategoryCompanySearchScreenState();
}

class _CategoryCompanySearchScreenState
    extends ConsumerState<CategoryCompanySearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  Timer? _debounce;
  String _debouncedQuery = '';

  static const _debounceMs = 400;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _onQueryChanged(String raw) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: _debounceMs), () {
      if (!mounted) return;
      setState(() => _debouncedQuery = raw.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    final categorySubtitle = localizedText(
      widget.categoryTitle,
      widget.categoryTitleAr,
      context,
    ).trim();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(
            Icons.arrow_back_ios_new,
            size: 20,
            color: Color(0xFF1F2937),
          ),
        ),
        centerTitle: true,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Search'.tr,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2937),
              ),
            ),
            if (categorySubtitle.isNotEmpty)
              Text(
                categorySubtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade600,
                ),
              ),
          ],
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                color: const Color(0xFFf8fafc),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF2676c7).withValues(alpha: 0.1),
                ),
              ),
              child: Row(
                children: [
                  const Gap(12),
                  Icon(CupertinoIcons.search, color: Colors.grey.shade600),
                  const Gap(12),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      focusNode: _searchFocus,
                      autofocus: true,
                      textInputAction: TextInputAction.search,
                      onChanged: _onQueryChanged,
                      onSubmitted: (v) {
                        _debounce?.cancel();
                        setState(() => _debouncedQuery = v.trim());
                      },
                      decoration: InputDecoration(
                        hintText: 'Search companies'.tr,
                        hintStyle:
                            AppFont.font16W600NearlyWhite.copyWith(color: Colors.grey),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                  ),
                  if (_controller.text.isNotEmpty)
                    IconButton(
                      onPressed: () {
                        _controller.clear();
                        _debounce?.cancel();
                        setState(() => _debouncedQuery = '');
                      },
                      icon: Icon(Icons.close, color: Colors.grey.shade500),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: CategoryCompanySearchResultsList(
              categoryId: widget.categoryId,
              query: _debouncedQuery,
            ),
          ),
        ],
      ),
    );
  }
}
