import 'package:flutter/widgets.dart';

import 'breakpoints.dart';
import 'device_type.dart';

/// Renders a different widget per [DeviceType] instead of scaling one
/// layout with width multipliers. Only the builders that are needed have to
/// be supplied — narrower ones fall back to the next-wider builder.
class Responsive extends StatelessWidget {
  const Responsive({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  final WidgetBuilder mobile;
  final WidgetBuilder? tablet;
  final WidgetBuilder? desktop;

  @override
  Widget build(BuildContext context) {
    final type = DeviceType.fromWidth(MediaQuery.sizeOf(context).width);
    return switch (type) {
      DeviceType.desktop => (desktop ?? tablet ?? mobile)(context),
      DeviceType.tablet => (tablet ?? mobile)(context),
      DeviceType.mobile => mobile(context),
    };
  }
}

/// Non-widget responsive helpers for values that don't warrant a full
/// widget swap (grid column counts, adaptive padding, dialog widths).
abstract final class ResponsiveValue {
  static int gridColumns(BuildContext context) =>
      switch (DeviceType.fromWidth(MediaQuery.sizeOf(context).width)) {
        DeviceType.mobile => 2,
        DeviceType.tablet => 4,
        DeviceType.desktop => 6,
      };

  static EdgeInsets pagePadding(BuildContext context) =>
      switch (DeviceType.fromWidth(MediaQuery.sizeOf(context).width)) {
        DeviceType.mobile => const EdgeInsets.symmetric(horizontal: 16),
        DeviceType.tablet => const EdgeInsets.symmetric(horizontal: 32),
        DeviceType.desktop => const EdgeInsets.symmetric(horizontal: 64),
      };

  /// Max width for forms and settings pages (and dialogs) on large
  /// screens: comfortable to read, not a phone-sized strip in a wide
  /// window.
  static double dialogWidth(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < Breakpoints.mobile) return width;
    // The design's forms: 680 with its 48 sides (pages keep 22 of them).
    return width < Breakpoints.tablet ? 560 : 628;
  }

  /// Max width for lists of rows (a logo, a name, a heart at the end):
  /// on a wide screen the row stays readable, the heart near the name.
  static double listMaxWidth(BuildContext context) =>
      switch (DeviceType.fromWidth(MediaQuery.sizeOf(context).width)) {
        DeviceType.mobile => double.infinity,
        DeviceType.tablet => 720,
        // The design's narrow pages: 880 with its 48 sides.
        DeviceType.desktop => 828,
      };

  /// Max width for full-bleed feed/content pages (dashboard tabs) on large
  /// screens, so a phone-shaped layout doesn't stretch edge to edge on a
  /// tablet or desktop/web window. Mobile keeps the full device width.
  static double contentMaxWidth(BuildContext context) =>
      switch (DeviceType.fromWidth(MediaQuery.sizeOf(context).width)) {
        DeviceType.mobile => double.infinity,
        // The design: 760 on a tablet; on a computer 1160 with its 48
        // sides (pages keep 22 of them, the frame adds the rest).
        DeviceType.tablet => 760,
        DeviceType.desktop => 1108,
      };
}
