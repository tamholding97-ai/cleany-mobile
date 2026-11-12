import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../responsive/device_type.dart';
import '../theme/custom_text_styles.dart';
import '../../l10n/strings_lookup.dart';

extension ContextX on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;

  DeviceType get deviceType => DeviceType.fromWidth(screenWidth);
  bool get isMobile => deviceType == DeviceType.mobile;
  bool get isTablet => deviceType == DeviceType.tablet;
  bool get isDesktop => deviceType == DeviceType.desktop;

  bool get isRtl => Directionality.of(this) == TextDirection.rtl;

  /// Shorthand for `AppLocalizations.of(context)`. Still does the same
  /// `InheritedWidget` lookup every call (and still must be called with a
  /// live `context` inside `build()` — that's what makes the widget
  /// rebuild when the locale changes), it just removes the boilerplate of
  /// typing the full static call at every use site.
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// The design's type for the current direction (`.h1`, `.small`, ...).
  CustomTextStyles get type => CustomTextStyles.of(this);

  /// The prototype's `t(key, params)` for a key built at runtime
  /// (`context.t('st_\$status')`); fixed keys use their `l10n` getter.
  String t(String key, [Map<String, Object?> params = const {}]) =>
      lookupString(l10n, key, params) ?? key;

  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  EdgeInsets get viewInsets => MediaQuery.viewInsetsOf(this);
  EdgeInsets get viewPadding => MediaQuery.viewPaddingOf(this);

  void unfocus() => FocusScope.of(this).unfocus();

  double breakpointValue({
    required double mobile,
    double? tablet,
    double? desktop,
  }) => switch (deviceType) {
    DeviceType.mobile => mobile,
    DeviceType.tablet => tablet ?? mobile,
    DeviceType.desktop => desktop ?? tablet ?? mobile,
  };
}
