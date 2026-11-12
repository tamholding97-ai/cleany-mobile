import 'package:flutter/widgets.dart';

/// Backs the `.w`/`.h` extensions in `num_extensions.dart`. Holds the
/// current screen size against a fixed design reference (iPhone-X-ish
/// 375x812 canvas) so a design value like `16.w` scales proportionally to
/// the real device.
///
/// [init] must be called once per frame from the widget tree above
/// `MaterialApp` (wired in `app/app.dart`'s `MaterialApp.router(builder:)`)
/// so the scale factors stay current across rotations/resizes.
class ResponsiveSizeConfig {
  ResponsiveSizeConfig._();

  static final ResponsiveSizeConfig instance = ResponsiveSizeConfig._();

  static const double designWidth = 375;
  static const double designHeight = 812;

  double _screenWidth = designWidth;
  double _screenHeight = designHeight;

  void init(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    _screenWidth = size.width;
    _screenHeight = size.height;
  }

  double get scaleWidth => _screenWidth / designWidth;
  double get scaleHeight => _screenHeight / designHeight;
}
