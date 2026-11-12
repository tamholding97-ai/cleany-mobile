import 'package:flutter/material.dart';

import 'custom_colors.dart';
import 'custom_text_styles.dart';

/// [ThemeData] for the design: light only. Most widgets read the tokens
/// and `context.type` directly; this makes the Material pieces that are
/// left (the text cursor, a plain `Text`) inherit the same look.
abstract final class AppTheme {
  static ThemeData light({required bool isArabic}) {
    final type = CustomTextStyles(isArabic);
    final body = type.body;
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: CustomColors.ink,
        onPrimary: CustomColors.paper,
        secondary: CustomColors.gold,
        onSecondary: CustomColors.ink,
        error: CustomColors.err,
        onError: CustomColors.white,
        surface: CustomColors.paper,
        onSurface: CustomColors.ink,
        onSurfaceVariant: CustomColors.ink3,
        outline: CustomColors.line2,
        outlineVariant: CustomColors.line,
        surfaceContainerHighest: CustomColors.paper2,
      ),
      scaffoldBackgroundColor: CustomColors.paper,
      canvasColor: CustomColors.paper,
      fontFamily: body.fontFamily,
      fontFamilyFallback: body.fontFamilyFallback,
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      focusColor: Colors.transparent,
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: CustomColors.ink,
        selectionColor: Color(0x3DC9A86A),
        selectionHandleColor: CustomColors.gold,
      ),
      dividerTheme: const DividerThemeData(
        color: CustomColors.line,
        thickness: 1,
        space: 1,
      ),
    );
    final text = base.textTheme.apply(
      fontFamily: body.fontFamily,
      fontFamilyFallback: body.fontFamilyFallback,
      bodyColor: CustomColors.ink,
      displayColor: CustomColors.ink,
    );
    return base.copyWith(
      textTheme: text.copyWith(
        bodyMedium: body,
        bodyLarge: body,
        bodySmall: type.small,
        titleLarge: type.h2,
        titleMedium: type.h3,
        headlineSmall: type.h1,
        labelLarge: type.bodyFont(size: 16, weight: 600),
      ),
    );
  }
}
