import 'package:flutter/material.dart';
import '../../config/app_color.dart';
import '../../gen/assets.gen.dart';
import '../../helper/responsive.dart';

class LogoWidget extends StatelessWidget {
  const LogoWidget({
    this.colorText,
    this.colorImage,
    super.key,
  });

  final Color? colorText;
  final Color? colorImage;

  @override
  Widget build(BuildContext context) {
    responsiveInit(context);
    return SizedBox(
      height: 180.h,
      child: Image.asset(
        'assets/base/logo-removebg-preview.png',
        color: AppColor.backGroundColor,
        height: 180.h,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => Icon(
          Icons.broken_image_outlined,
          size: 80,
          color: AppColor.backGroundColor,
        ),
      ),
    );
  }
}
