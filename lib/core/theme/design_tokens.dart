import 'package:flutter/widgets.dart';

import 'css_paint.dart';

/// `--g`: the screen's side gutter.
const double kGutter = 20;

/// `--r-*`.
abstract final class Radii {
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 22;
  static const double xl = 28;
  static const double pill = 999;
}

/// `--sh-*`.
abstract final class Shadows {
  static const sh1 = [
    CssShadow(y: 1, blur: 2, color: Color(0x0D1E1914)),
    CssShadow(y: 2, blur: 10, spread: -4, color: Color(0x141E1914)),
  ];
  static const sh2 = [
    CssShadow(y: 1, blur: 2, color: Color(0x0D1E1914)),
    CssShadow(y: 14, blur: 34, spread: -14, color: Color(0x471E1914)),
  ];
  static const sh3 = [
    CssShadow(y: 24, blur: 60, spread: -18, color: Color(0x8017120E)),
  ];
}

/// The design's easings and durations.
abstract final class Motion {
  /// `--ease`.
  static const ease = Cubic(0.22, 0.8, 0.2, 1);

  /// `--ease-io`.
  static const easeIo = Cubic(0.75, 0, 0.2, 1);

  /// `--spring`: overshoots.
  static const spring = Cubic(0.32, 1.32, 0.52, 1);

  /// CSS's own default (`transition: background .2s`).
  static const cssEase = Cubic(0.25, 0.1, 0.25, 1);

  /// Splash and first-screen reveal.
  static const reveal = Cubic(0.16, 1, 0.3, 1);

  static const pushIn = Duration(milliseconds: 440);
  static const popOut = Duration(milliseconds: 360);
  static const fadeUp = Duration(milliseconds: 340);
  static const tabIn = Duration(milliseconds: 220);
  static const sheetUp = Duration(milliseconds: 460);
  static const sheetDown = Duration(milliseconds: 280);
}

/// The spacing `.gap-*` classes use a lot of, shared and const.
abstract final class Gaps {
  static const y4 = SizedBox(height: 4);
  static const y6 = SizedBox(height: 6);
  static const y8 = SizedBox(height: 8);
  static const y10 = SizedBox(height: 10);
  static const y12 = SizedBox(height: 12);
  static const y14 = SizedBox(height: 14);
  static const y16 = SizedBox(height: 16);
  static const y18 = SizedBox(height: 18);
  static const y20 = SizedBox(height: 20);
  static const y24 = SizedBox(height: 24);
  static const x4 = SizedBox(width: 4);
  static const x6 = SizedBox(width: 6);
  static const x8 = SizedBox(width: 8);
  static const x10 = SizedBox(width: 10);
  static const x12 = SizedBox(width: 12);
  static const x14 = SizedBox(width: 14);
  static const x16 = SizedBox(width: 16);
  static const x18 = SizedBox(width: 18);
  static const x20 = SizedBox(width: 20);
  static const x24 = SizedBox(width: 24);
}
