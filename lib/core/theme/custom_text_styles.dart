import 'package:flutter/material.dart';

import 'custom_colors.dart';

/// The design's type (`.display`, `.h1`, `.small`, `.eyebrow`, ...), per
/// direction: Arabic has its own fonts, sizes and line heights. Build with
/// `context.type` so it follows the language.
///
/// CSS numbers come across unchanged. Line height uses
/// [TextLeadingDistribution.even] (CSS's half-leading); letter spacing
/// converts from `em`; weights go through `wght` so 550 and 650 are real,
/// and Bricolage's `opsz` tracks the font size as a browser's automatic
/// optical sizing does.
class CustomTextStyles {
  const CustomTextStyles(this.isRtl);

  factory CustomTextStyles.of(BuildContext context) =>
      CustomTextStyles(Directionality.of(context) == TextDirection.rtl);

  final bool isRtl;

  static const bricolage = 'Bricolage Grotesque';
  static const instrument = 'Instrument Sans';
  static const alexandria = 'Alexandria';
  static const plex = 'IBM Plex Sans Arabic';

  String get displayFamily => isRtl ? alexandria : bricolage;
  String get bodyFamily => isRtl ? plex : instrument;
  List<String> get displayFallback => [isRtl ? bricolage : alexandria];
  List<String> get bodyFallback => [isRtl ? instrument : plex];

  /// `--f-display` at the given CSS values. [height] left out inherits
  /// the app's line height, as CSS does.
  TextStyle displayFont({
    required double size,
    double weight = 700,
    double em = 0,
    double? height,
    Color? color,
    bool tabular = false,
  }) => _build(
    family: displayFamily,
    fallback: displayFallback,
    size: size,
    weight: weight,
    em: em,
    height: height ?? baseHeight,
    color: color,
    tabular: tabular,
  );

  /// `--f-body` at the given CSS values.
  TextStyle bodyFont({
    required double size,
    double weight = 400,
    double em = 0,
    double? height,
    Color? color,
    bool tabular = false,
  }) => _build(
    family: bodyFamily,
    fallback: bodyFallback,
    size: size,
    weight: weight,
    em: em,
    height: height ?? baseHeight,
    color: color,
    tabular: tabular,
  );

  // `.app`: what everything inherits.
  double get baseSize => isRtl ? 15.5 : 15;
  double get baseHeight => isRtl ? 1.6 : 1.45;

  TextStyle get body =>
      bodyFont(size: baseSize, height: baseHeight, color: CustomColors.ink);

  /// `.display`: sized per use.
  TextStyle display(double size, {Color? color}) => displayFont(
    size: size,
    em: isRtl ? 0 : -0.035,
    height: isRtl ? 1.3 : 1.02,
    color: color,
  );

  TextStyle get h1 => isRtl
      ? displayFont(size: 25, height: 1.35, color: CustomColors.ink)
      : displayFont(
          size: 28,
          weight: 650,
          em: -0.03,
          height: 1.08,
          color: CustomColors.ink,
        );

  TextStyle get h2 => isRtl
      ? displayFont(size: 19, height: 1.35, color: CustomColors.ink)
      : displayFont(
          size: 21,
          weight: 650,
          em: -0.02,
          height: 1.18,
          color: CustomColors.ink,
        );

  TextStyle get h3 =>
      bodyFont(size: 16.5, weight: 600, height: 1.3, color: CustomColors.ink);

  TextStyle get small =>
      bodyFont(size: 13, height: 1.45, color: CustomColors.ink);

  TextStyle get tiny =>
      bodyFont(size: 12, height: 1.35, color: CustomColors.ink);

  /// Uppercase through [upper]: the Arabic has no capitals.
  TextStyle get eyebrow => isRtl
      ? bodyFont(size: 13, weight: 600, color: CustomColors.goldInk)
      : bodyFont(
          size: 11.5,
          weight: 600,
          em: 0.16,
          color: CustomColors.goldInk,
        );

  TextStyle get largeTitle => isRtl
      ? displayFont(size: 30, height: 1.25, color: CustomColors.ink)
      : displayFont(
          size: 34,
          weight: 650,
          em: -0.035,
          height: 1.04,
          color: CustomColors.ink,
        );

  TextStyle get linkBtn =>
      bodyFont(size: 14, weight: 600, color: CustomColors.goldInk);

  TextStyle get groupLabel => isRtl
      ? bodyFont(size: 13.5, weight: 600, color: CustomColors.ink3)
      : bodyFont(size: 12.5, weight: 600, em: 0.06, color: CustomColors.ink3);

  TextStyle get rowTitle =>
      bodyFont(size: 15, weight: 550, height: 1.3, color: CustomColors.ink);

  TextStyle get rowSub =>
      bodyFont(size: 13, height: 1.4, color: CustomColors.ink3);

  /// `text-transform: uppercase`, which the Arabic rules switch off.
  String upper(String text) => isRtl ? text : text.toUpperCase();

  static TextStyle _build({
    required String family,
    required List<String> fallback,
    required double size,
    required double weight,
    required double em,
    required double? height,
    required Color? color,
    required bool tabular,
  }) {
    final isDisplay = family == bricolage || family == alexandria;
    return TextStyle(
      inherit: false,
      fontFamily: family,
      fontFamilyFallback: fallback,
      fontSize: size,
      height: height,
      letterSpacing: em * size,
      color: color,
      leadingDistribution: TextLeadingDistribution.even,
      textBaseline: TextBaseline.alphabetic,
      decoration: TextDecoration.none,
      fontWeight: _nearestWeight(family, weight),
      fontVariations: _variations(weight, size, isDisplay: isDisplay),
      fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
    );
  }

  /// `.mono`: `font-variant-numeric: tabular-nums`.
  static TextStyle tabular(TextStyle style) =>
      style.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  /// IBM Plex is static: CSS would pick the next weight up (550 → 600,
  /// 650 → 700). The variable faces take [_variations]; [FontWeight] is
  /// set too so fallbacks and bold-text settings agree.
  static FontWeight _nearestWeight(String family, double weight) {
    final w = family == plex
        ? (weight <= 400
              ? 400
              : weight <= 500
              ? 500
              : weight <= 600
              ? 600
              : 700)
        : weight;
    return FontWeight.values[((w / 100).round() - 1).clamp(0, 8)];
  }

  static List<FontVariation> _variations(
    double weight,
    double size, {
    required bool isDisplay,
  }) => [
    FontVariation('wght', weight),
    if (isDisplay) FontVariation('opsz', size.clamp(12, 96).toDouble()),
  ];
}

/// Changing a built style's numbers, so `.h1` at 32px keeps its axes,
/// tracking and family in step. Use instead of `copyWith(fontSize:)`.
extension CssTextStyle on TextStyle {
  /// `font-size: <size>px`.
  TextStyle size(double size) {
    final old = fontSize ?? size;
    final weight = _wght ?? _fromFontWeight;
    return copyWith(
      fontSize: size,
      letterSpacing: letterSpacing == null ? null : letterSpacing! * size / old,
      fontVariations: CustomTextStyles._variations(
        weight,
        size,
        isDisplay: _isDisplay,
      ),
    );
  }

  /// `font-weight: <weight>`.
  TextStyle weight(double weight) => copyWith(
    fontWeight: CustomTextStyles._nearestWeight(fontFamily ?? '', weight),
    fontVariations: CustomTextStyles._variations(
      weight,
      fontSize ?? 14,
      isDisplay: _isDisplay,
    ),
  );

  /// `letter-spacing: <em>em` at the current size.
  TextStyle em(double em) => copyWith(letterSpacing: em * (fontSize ?? 14));

  bool get _isDisplay =>
      fontFamily == CustomTextStyles.bricolage ||
      fontFamily == CustomTextStyles.alexandria;

  double? get _wght {
    for (final v in fontVariations ?? const <FontVariation>[]) {
      if (v.axis == 'wght') return v.value;
    }
    return null;
  }

  double get _fromFontWeight =>
      (fontWeight ?? FontWeight.w400).value.toDouble();
}
