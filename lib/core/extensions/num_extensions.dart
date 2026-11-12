import 'package:flutter/widgets.dart';

import '../responsive/responsive_size_config.dart';

/// Responsive-sizing and spacing shortcuts for numeric literals.
///
/// - `.w` / `.h` — scale a design-reference pixel value (against a 375x812
///   canvas) to the real device size. Use for widths/heights/icon sizes
///   that should grow or shrink with the screen, e.g. `Icon(size: 24.w)`.
/// - `.x` / `.y` — spacing shortcuts that return a [SizedBox]. Use for gaps
///   in a `Row`/`Column`, e.g. `16.x` is horizontal space in a `Row`,
///   `16.y` is vertical space in a `Column`. These are fixed spacing, not
///   scaled — use `.w`/`.h` first if a value needs to scale, then `.x`/`.y`
///   for plain gaps. For a *standard* gap, prefer the fixed, `const` scale
///   in `core/theme/design_tokens.dart` (`Gaps.y16`, etc.) instead — reach for
///   `.x`/`.y` for one-off values outside that scale.
extension NumResponsiveX on num {
  double get w => this * ResponsiveSizeConfig.instance.scaleWidth;
  double get h => this * ResponsiveSizeConfig.instance.scaleHeight;

  SizedBox get x => SizedBox(width: toDouble());
  SizedBox get y => SizedBox(height: toDouble());
}
