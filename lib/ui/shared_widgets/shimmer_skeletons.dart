import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../config/app_color.dart';
import 'shimmer_loader.dart';

/// Banner / slider placeholder (full width when [width] is null).
class ShimmerBanner extends StatelessWidget {
  const ShimmerBanner({
    super.key,
    this.width,
    this.height = 200,
    this.borderRadius = 16,
  });

  final double? width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final w = width ?? MediaQuery.sizeOf(context).width - 32;
    return ShimmerLoader(
      width: w,
      height: height,
      borderRadius: borderRadius,
    );
  }
}

/// Generic list row placeholder (avatar + text lines).
class ShimmerListTile extends StatelessWidget {
  const ShimmerListTile({
    super.key,
    this.leadingSize = 48,
    this.lineCount = 2,
  });

  final double leadingSize;
  final int lineCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShimmerLoader(
          width: leadingSize,
          height: leadingSize,
          borderRadius: 12,
        ),
        const Gap(14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShimmerLoader(
                width: double.infinity,
                height: 14,
                borderRadius: 6,
              ),
              if (lineCount > 1) ...[
                const Gap(8),
                ShimmerLoader(
                  width: 140,
                  height: 12,
                  borderRadius: 6,
                ),
              ],
              if (lineCount > 2) ...[
                const Gap(6),
                ShimmerLoader(
                  width: 100,
                  height: 12,
                  borderRadius: 6,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Featured company / provider card shape (matches home featured company rows).
class ShimmerDoctorCard extends StatelessWidget {
  const ShimmerDoctorCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColor.shipmentTileColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerLoader(
            width: 90,
            height: 90,
            borderRadius: 10,
          ),
          const Gap(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ShimmerLoader(
                        width: double.infinity,
                        height: 16,
                        borderRadius: 6,
                      ),
                    ),
                    const Gap(8),
                    ShimmerLoader(
                      width: 48,
                      height: 20,
                      borderRadius: 6,
                    ),
                  ],
                ),
                const Gap(8),
                ShimmerLoader(
                  width: double.infinity,
                  height: 12,
                  borderRadius: 6,
                ),
                const Gap(6),
                ShimmerLoader(
                  width: 160,
                  height: 12,
                  borderRadius: 6,
                ),
                const Gap(12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ShimmerLoader(
                      width: 90,
                      height: 16,
                      borderRadius: 6,
                    ),
                    ShimmerLoader(
                      width: 96,
                      height: 40,
                      borderRadius: 22,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Default full-screen / scrollable list placeholder for [AsyncLoading].
class DefaultAsyncLoadingShimmer extends StatelessWidget {
  const DefaultAsyncLoadingShimmer({
    super.key,
    this.itemCount = 8,
    this.padding = const EdgeInsets.all(16),
  });

  final int itemCount;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: padding,
      child: Column(
        children: List.generate(
          itemCount,
          (i) => Padding(
            padding: EdgeInsets.only(bottom: i < itemCount - 1 ? 12 : 0),
            child: const ShimmerListTile(),
          ),
        ),
      ),
    );
  }
}

/// Company details hero + body lines while [fetchCompanyDetailsProvider] loads.
class ShimmerCompanyDetailsBody extends StatelessWidget {
  const ShimmerCompanyDetailsBody({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerLoader(width: w, height: 240, borderRadius: 0),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerLoader(width: 200, height: 24, borderRadius: 8),
                const Gap(16),
                ShimmerLoader(width: w - 40, height: 14, borderRadius: 6),
                const Gap(8),
                ShimmerLoader(width: w - 40, height: 14, borderRadius: 6),
                const Gap(8),
                ShimmerLoader(width: 160, height: 14, borderRadius: 6),
                const Gap(24),
                const ShimmerListTile(leadingSize: 40, lineCount: 2),
                const Gap(12),
                const ShimmerListTile(leadingSize: 40, lineCount: 2),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
