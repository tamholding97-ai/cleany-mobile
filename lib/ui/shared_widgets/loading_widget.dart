import 'package:flutter/material.dart';
import '../../helper/responsive.dart';
import 'shimmer_loader.dart';

class LoadingWidget extends StatelessWidget {
  const LoadingWidget({super.key, this.color, this.size = 30});

  /// Kept for API compatibility; shimmer uses theme [AppColor] tokens instead.
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    responsiveInit(context);
    return Center(
      child: ShimmerLoader(
        width: size,
        height: size,
        borderRadius: size / 2,
      ),
    );
  }
}
