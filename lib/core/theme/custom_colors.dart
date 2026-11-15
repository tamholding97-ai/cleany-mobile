import 'package:flutter/painting.dart';

import 'css_paint.dart';

/// The design's colour tokens (`styles.css` `:root`), under the same names.
/// Feature code uses these rather than raw `Color(0xFF...)` literals; a
/// colour that only one screen's CSS has stays with that screen.
abstract final class CustomColors {
  static const paper = Color(0xFFFAF7F2);
  static const paper2 = Color(0xFFF3EEE6);
  static const paper3 = Color(0xFFEBE4D9);
  static const card = Color(0xFFFFFDFA);

  static const ink = Color(0xFF1E1914);
  static const ink2 = Color(0xFF5A4F45);

  /// Secondary text: 4.5:1 or more on paper, card, paper2/3 and goldSoft
  /// (WCAG AA for small text; was #85796D, 3.4–4.2:1).
  static const ink3 = Color(0xFF6F6357);
  static const ink4 = Color(0xFFB3A798);
  static const line = Color(0x141E1914);
  static const line2 = Color(0x261E1914);

  static const night = Color(0xFF17120E);
  static const night2 = Color(0xFF221A14);
  static const night3 = Color(0xFF30261D);
  static const nightFg = Color(0xFFF1E9DC);
  static const nightFg2 = Color(0xFFB9AC9C);
  static const nightLine = Color(0x1FF1E9DC);

  static const gold = Color(0xFFC9A86A);
  static const goldInk = Color(0xFF7D5E2B);
  static const goldSoft = Color(0xFFF4EAD6);
  static const goldLine = Color(0x73C9A86A);

  static const ok = Color(0xFF2B7651);
  static const okSoft = Color(0xFFE2F0E7);
  static const warn = Color(0xFF93600F);
  static const warnSoft = Color(0xFFF7EBD4);
  static const info = Color(0xFF2F5876);
  static const infoSoft = Color(0xFFE3ECF2);
  static const err = Color(0xFFA8281F);
  static const errSoft = Color(0xFFF7E2DF);

  static const white = Color(0xFFFFFFFF);

  /// `--champ`: the gold of text, logos and small marks.
  static const champ = CssLinearGradient(
    angle: 110,
    colors: [
      Color(0xFF94713E),
      Color(0xFFBF9B5F),
      Color(0xFFE1C99A),
      Color(0xFFC29F63),
      Color(0xFF8F6D3B),
    ],
    stops: [0, 0.26, 0.46, 0.64, 1],
  );

  /// `--champ-btn`: the gold of the primary button.
  static const champBtn = CssLinearGradient(
    angle: 112,
    colors: [
      Color(0xFFB28A50),
      Color(0xFFD6B882),
      Color(0xFFF1DFB8),
      Color(0xFFD4B27A),
      Color(0xFFA67E44),
    ],
    stops: [0, 0.34, 0.5, 0.66, 1],
  );

  /// `#g-champ`: the sparkle's fill.
  static const champSpark = LinearGradient(
    begin: Alignment(-0.8, -1),
    end: Alignment(0.8, 1),
    colors: [
      Color(0xFF94713E),
      Color(0xFFC29F63),
      Color(0xFFF1DFB8),
      Color(0xFFD2B079),
      Color(0xFF8F6D3B),
    ],
    stops: [0, 0.3, 0.5, 0.68, 1],
  );
}
