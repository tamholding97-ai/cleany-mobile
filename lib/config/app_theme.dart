import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_color.dart';

/// Light theme using a font that covers Latin UI; paired with [getLightThemeArabic] for `ar`.
ThemeData getLightTheme() {
  return FlexThemeData.light(
      scaffoldBackground: Colors.white,
      appBarStyle: FlexAppBarStyle.background,
      colors: const FlexSchemeColor(
        primary: AppColor.primary,
        secondary: Colors.white,
      ),
      primaryTextTheme: GoogleFonts.readexProTextTheme(),
      scheme: FlexScheme.blueM3,
      textTheme: GoogleFonts.readexProTextTheme(),
      fontFamily: GoogleFonts.readexPro().fontFamily,
      primary: AppColor.primary,
      colorScheme: const ColorScheme.light(
        primary: AppColor.primary,
        secondary: AppColor.primary,
      ),
  ).copyWith(
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: AppColor.mineShaft,
      selectionColor: AppColor.backGroundColor.withOpacity(0.22),
      selectionHandleColor: AppColor.backGroundColor,
    ),
  );
}

/// Arabic UI: Cairo supports Arabic and Latin glyphs for mixed content.
ThemeData getLightThemeArabic() {
  final cairo = GoogleFonts.cairoTextTheme();
  return FlexThemeData.light(
      scaffoldBackground: Colors.white,
      appBarStyle: FlexAppBarStyle.background,
      colors: const FlexSchemeColor(
        primary: AppColor.primary,
        secondary: Colors.white,
      ),
      primaryTextTheme: cairo,
      scheme: FlexScheme.blueM3,
      textTheme: cairo,
      fontFamily: GoogleFonts.cairo().fontFamily,
      primary: AppColor.primary,
      colorScheme: const ColorScheme.light(
        primary: AppColor.primary,
        secondary: AppColor.primary,
      ),
  ).copyWith(
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: AppColor.mineShaft,
      selectionColor: AppColor.backGroundColor.withOpacity(0.22),
      selectionHandleColor: AppColor.backGroundColor,
    ),
  );
}

ThemeData getDarkTheme() {
  return FlexThemeData.dark(
      scaffoldBackground: const Color(0xff151518),
      appBarStyle: FlexAppBarStyle.scaffoldBackground,
      colors: const FlexSchemeColor(
        primary: AppColor.primary,
        secondary: Colors.white,
      ),
      primaryTextTheme: GoogleFonts.manropeTextTheme(),
      scheme: FlexScheme.greenM3,
      textTheme: GoogleFonts.manropeTextTheme(),
      fontFamily: GoogleFonts.manrope().fontFamily,
      primary: AppColor.primary,
      colorScheme: const ColorScheme.light(
        primary: AppColor.primary,
        secondary: AppColor.primary,
      ),
  ).copyWith(
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: const Color(0xFFE0E0E0),
      selectionColor: AppColor.backGroundColor.withOpacity(0.35),
      selectionHandleColor: AppColor.primaryWhite2,
    ),
  );
}
