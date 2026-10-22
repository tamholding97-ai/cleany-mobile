import 'package:flutter/material.dart';
import 'package:get/get.dart';

abstract class AppColor {
  static Color get white =>
      Get.isDarkMode ? const Color(0xff151518) : Colors.white;

  static Color get nearlyWhite =>
      Get.isDarkMode ? const Color(0xff283046) : Colors.white;

  static Color get grey3 =>
      Get.isDarkMode ? const Color(0xff777777) : Colors.white;

  static Color get grey_3 =>
      Get.isDarkMode ? const Color(0xff929898) : const Color(0xffD9D9D9);

  static Color get gray_3 =>
      Get.isDarkMode ? const Color(0xff777777) : const Color(0xffD9D9D9);

  static Color get whiteOrGrey =>
      Get.isDarkMode ? const Color(0xff929898) : Colors.white;

  static Color get black =>
      Get.isDarkMode ? Colors.white : const Color(0xff161d31);
  static const Color green = Color(0xff00A991);
  static const Color green1 = Color(0xff29CD00);
  static Color danger = const Color(0xffE34E00);
  static Color danger2 = Get.isDarkMode ? Colors.red.shade900 : Colors.red;
  static Color orange = Colors.orange;
  static Color gold = Color(0xffFFFF00);
  static const Color primary = Color(0xffFDFFFE);
  static const Color primaryWhite2 = Color(0xff82EDD8);
  static Color primaryWhite =
      Get.isDarkMode ? const Color(0xff161d31) : const Color(0xffF0EBEB);
  static const Color primary2 = Color(0xffd2c1c1);
  static const Color primary3 = Color(0xffE9E1E1);
  static const Color primary4 = Color(0xff241180);
  static const Color primary5 = Color(0xffB9C3CF);
  static const Color mineShaft = Color(0xff222222);
  static const Color backGroundColor = Color(0xFF4299f0);

  static Color get shipmentTileColor =>
      Get.isDarkMode ? const Color(0xff2f2f2f) : Colors.white;

  static const Color primaryDark = Color(0xff2EC1D1);

  static Color get backGround =>
      Get.isDarkMode ? const Color(0xff303030) : const Color(0xffEAEAEA);

  static Color get disabled =>
      Get.isDarkMode ? const Color(0xff9EACAD) : const Color(0xffC0CDCE);

  static Color get grey2 =>
      Get.isDarkMode ? const Color(0xff929898) : const Color(0xff656969);

  static Color get grey1 => const Color(0xffd0d9e5);

  /// Shimmer skeleton base (theme-aware; pairs with [shimmerHighlight]).
  static Color get shimmerBase =>
      Get.isDarkMode ? const Color(0xff3D3D3D) : gray_3;

  /// Shimmer skeleton highlight sweep (theme-aware).
  static Color get shimmerHighlight =>
      Get.isDarkMode ? const Color(0xff505050) : grey1;

  /// Low-contrast shimmer on primary-colored buttons (near-white pulse).
  static Color get onColoredButtonShimmerLow =>
      primary.withValues(alpha: Get.isDarkMode ? 0.28 : 0.38);

  /// Highlight for shimmer on primary-colored buttons.
  static Color get onColoredButtonShimmerHigh =>
      primary.withValues(alpha: 0.95);
  static const unselectedNavBar = Color(0xff707070);
  static Color cardColor = Colors.white.withAlpha(100);

  static BoxShadow defaultShadow = BoxShadow(
      color: Colors.black.withAlpha(40),
      offset: Offset(0, 3),
      blurRadius: 8,
      spreadRadius: 0);

  static BoxShadow lightShadow = BoxShadow(
      color: Colors.grey.withAlpha(120),
      offset: Offset(0, 3),
      blurRadius: 8,
      spreadRadius: 0);
}
