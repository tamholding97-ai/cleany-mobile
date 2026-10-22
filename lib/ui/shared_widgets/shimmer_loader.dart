import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../config/app_color.dart';

/// Generic rectangular shimmer placeholder.
class ShimmerLoader extends StatelessWidget {
  const ShimmerLoader({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 8,
  });

  final double? width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColor.shimmerBase,
      highlightColor: AppColor.shimmerHighlight,
      period: const Duration(milliseconds: 1200),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColor.shimmerBase,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

/// Small circular shimmer for busy actions on solid [AppColor.backGroundColor] buttons.
class AccentButtonShimmerLoader extends StatelessWidget {
  const AccentButtonShimmerLoader({super.key, this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColor.onColoredButtonShimmerLow,
      highlightColor: AppColor.onColoredButtonShimmerHigh,
      period: const Duration(milliseconds: 1200),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColor.onColoredButtonShimmerLow,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
