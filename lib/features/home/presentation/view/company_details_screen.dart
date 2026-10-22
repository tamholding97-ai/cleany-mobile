import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/core/guest_mode_guard.dart';
import 'package:Cleany/features/favourites/domain/use_cases/favourites_use_cases.dart';
import 'package:Cleany/features/favourites/presentation/providers/favourites_provider.dart';
import 'package:Cleany/features/home/presentation/managers/home_provider.dart';
import 'package:Cleany/features/home/presentation/view/service_selection_screen.dart';
import 'package:Cleany/features/home/data/models/company_model.dart';
import 'package:Cleany/features/home/presentation/view/widgets/company_details_top_actions.dart';
import 'package:Cleany/helper/localized_text.dart';
import 'package:Cleany/helper/riverpod.dart';
import 'package:Cleany/main.dart';
import 'package:Cleany/ui/shared_widgets/shimmer_skeletons.dart';
import 'package:Cleany/ui/ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';

String _buildCompanyShareText(GetCompanies c, BuildContext context) {
  final nameRaw = localizedText(c.name, c.nameAr, context).trim();
  final name = nameRaw.isEmpty ? 'Cleany partner' : nameRaw;
  final rating = localizedText(c.rating, c.ratingAr, context).trim();
  final price = localizedText(c.price, c.priceAr, context).trim();
  final buf = StringBuffer();
  buf.writeln(name);
  buf.writeln('');
  if (rating.isNotEmpty) buf.writeln('Rating: $rating ⭐');
  if (price.isNotEmpty) buf.writeln('From $price');
  buf.writeln('');
  buf.writeln('Book this provider on Cleany.');
  return buf.toString();
}

const Map<String, IconData> _pickupOptions = {
  'Free Pickup': Icons.local_florist_sharp,
  '24h Express': Icons.watch_later_sharp,
  'Eco-friendly': Icons.eco,
};

/// True when [text] needs more than [maxLines] lines at [maxWidth] (show "Read more").
bool _descriptionExceedsLineLimit(
  String text,
  TextStyle style,
  double maxWidth,
  TextDirection direction, {
  int maxLines = 5,
}) {
  final t = text.trim();
  if (t.isEmpty) return false;
  final painter = TextPainter(
    text: TextSpan(text: t, style: style),
    maxLines: maxLines,
    textDirection: direction,
  )..layout(maxWidth: maxWidth);
  return painter.didExceedMaxLines;
}

class CompanyDetailsScreen extends ConsumerStatefulWidget {
  const CompanyDetailsScreen({super.key, required this.companyId});

  final int companyId;
  @override
  ConsumerState<CompanyDetailsScreen> createState() =>
      _CompanyDetailsScreenState();
}

class _CompanyDetailsScreenState extends ConsumerState<CompanyDetailsScreen> {
  bool _isDescriptionExpanded = false;
  bool _favouriteBusy = false;

  Future<void> _toggleFavourite() async {
    if (!mounted) return;
    if (GuestModeGuard.blockIfNeedsSignIn(
      context,
      message: 'Please log in to save favourites.'.tr,
    )) {
      return;
    }
    if (_favouriteBusy) return;
    setState(() => _favouriteBusy = true);
    final res = await getIt<ToggleFavouriteUseCase>().call(widget.companyId);
    if (!mounted) return;
    setState(() => _favouriteBusy = false);
    res.fold(
      (l) => UIHelper.showSnackBar(l.message, context),
      (msg) {
        ref.invalidate(fetchFavouritesProvider);
        if (msg.isNotEmpty) UIHelper.showSnackBar(msg, context);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final companyDetails =
        ref.watch(fetchCompanyDetailsProvider(widget.companyId));

    return Scaffold(
        backgroundColor: Colors.white,
        bottomNavigationBar: companyDetails.maybeWhen(
          data: (c) => Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 12,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (GuestModeGuard.blockIfNeedsSignIn(
                          context,
                          message: 'Please log in to book a service.'.tr,
                        )) {
                          return;
                        }
                        Get.to(
                          () => ServiceSelectionScreen(
                            services: c.services ?? [],
                            companyId: c.id ?? widget.companyId,
                            maxStaff: c.maxStaff,
                            priceStaff: c.priceStaff,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColor.backGroundColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Book a service',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward, size: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          orElse: () => const SizedBox.shrink(),
        ),
        body: companyDetails.customWhen(
            ref: ref,
            refreshable: fetchCompanyDetailsProvider(widget.companyId).future,
            loading: () => const ShimmerCompanyDetailsBody(),
            data: (companyDetails) {
              final favAsync = ref.watch(fetchFavouritesProvider);
              final isFavourite = favAsync.maybeWhen(
                data: (list) =>
                    list.any((c) => c.id == widget.companyId),
                orElse: () => false,
              );
              final visiblePickupOptions = companyDetails.freeDelivery == 1
                  ? _pickupOptions.entries.toList()
                  : _pickupOptions.entries
                      .where((entry) => entry.key != 'Free Pickup')
                      .toList();
              final description = localizedText(
                companyDetails.description,
                companyDetails.descriptionAr,
                context,
              ).trim();
              final descStyle = TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Colors.grey.shade700,
              );
              final maxDescWidth = MediaQuery.sizeOf(context).width - 40;
              final shouldShowReadMore = _descriptionExceedsLineLimit(
                description,
                descStyle,
                maxDescWidth,
                Directionality.of(context),
                maxLines: 5,
              );
              return ListView(
                padding: EdgeInsets.zero,
                children: [
                  Stack(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 240,
                        child: Image.network(
                          companyDetails.logo ?? '',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: const Color(0xFFE5E7EB),
                            child: const Icon(Icons.store,
                                size: 80, color: Colors.grey),
                          ),
                        ),
                      ),
                      Positioned(
                        top: MediaQuery.of(context).padding.top + 8,
                        left: 16,
                        child: Material(
                          color: Colors.white.withOpacity(0.9),
                          shape: const CircleBorder(),
                          child: InkWell(
                            onTap: () => Get.back(),
                            customBorder: const CircleBorder(),
                            child: const Padding(
                              padding: EdgeInsets.all(12),
                              child: Icon(Icons.arrow_forward_ios,
                                  size: 18, color: Color(0xFF1F2937)),
                            ),
                          ),
                        ),
                      ),
                      CompanyDetailsTopActions(
                        isFavourite: isFavourite,
                        favouriteBusy: _favouriteBusy,
                        onFavouriteTap: _toggleFavourite,
                        shareText:
                            _buildCompanyShareText(companyDetails, context),
                        shareSubject: localizedText(
                              companyDetails.name,
                              companyDetails.nameAr,
                              context,
                            )
                            .trim()
                            .isNotEmpty
                            ? localizedText(
                                companyDetails.name,
                                companyDetails.nameAr,
                                context,
                              ).trim()
                            : 'Cleany',
                      ),
                    ],
                  ),
                  Transform.translate(
                    offset: const Offset(0, -24),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(20),
                            topRight: Radius.circular(20)),
                        // boxShadow: [
                        //   BoxShadow(
                        //     color: Color(0x0D000000),
                        //     blurRadius: 12,
                        //     offset: Offset(0, -2),
                        //   ),
                        // ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Text(
                                  () {
                                    final n = localizedText(
                                      companyDetails.name,
                                      companyDetails.nameAr,
                                      context,
                                    ).trim();
                                    return n.isEmpty ? 'no company name' : n;
                                  }(),
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1F2937),
                                  ),
                                ),
                              ),
                              if (companyDetails.isVerified == 1)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Color(0xFFecf5fd),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'VERIFIED'.tr,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColor.backGroundColor,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(Icons.star,
                                  size: 18, color: Color(0xFFf59e0b)),
                              const SizedBox(width: 4),
                              Text(
                                localizedText(
                                  companyDetails.rating,
                                  companyDetails.ratingAr,
                                  context,
                                ),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1F2937),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                width: 4,
                                height: 4,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF9CA3AF),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '2.4k Reviews'.tr,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                width: 4,
                                height: 4,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF9CA3AF),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Top Rated'.tr,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF2676C7),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 52,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: EdgeInsets.zero,
                              itemCount: visiblePickupOptions.length,
                              itemBuilder: (context, index) {
                                final entry = visiblePickupOptions[index];
                                return Padding(
                                  padding: EdgeInsets.only(
                                      right:
                                          index < visiblePickupOptions.length - 1
                                          ? 12
                                          : 0),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF3F4F6),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(entry.value,
                                            size: 18,
                                            color: AppColor.backGroundColor),
                                        const SizedBox(width: 8),
                                        Text(
                                          entry.key,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                            color: Color(0xFF1F2937),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'About Our Expertise'.tr,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                         description,
                          style: descStyle,
                          maxLines: _isDescriptionExpanded ? null : 5,
                          overflow: _isDescriptionExpanded
                              ? TextOverflow.visible
                              : TextOverflow.ellipsis,
                        ),
                        if (shouldShowReadMore) ...[
                          const SizedBox(height: 6),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _isDescriptionExpanded =
                                    !_isDescriptionExpanded;
                              });
                            },
                            child: Text(
                              _isDescriptionExpanded
                                  ? 'Read less'.tr
                                  : 'Read more'.tr,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF2676C7),
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SPECIALTIES'.tr,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF6B7280),
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: (companyDetails.specialties ?? [])
                              .where(
                                (s) => localizedText(
                                  s.name,
                                  s.nameAr,
                                  context,
                                ).trim().isNotEmpty,
                              )
                              .map(
                                (specialty) => Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF3F4F6),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    localizedText(
                                      specialty.name,
                                      specialty.nameAr,
                                      context,
                                    ).trim(),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }));
  }
}
