import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

/// Used by data models for bilingual display without pulling in [GetIt].
class LocaleHelper {
  LocaleHelper._();

  static bool isArabic() => Get.locale?.languageCode == 'ar';

  /// For [ListView] with [Axis.horizontal]: when the app is already under RTL
  /// [Directionality], the scroll origin is correct with [reverse] false; using
  /// [reverse] true as well flips twice and the list starts from the left again.
  ///
  /// When locale is Arabic but layout is still LTR, [reverse] is needed.
  static bool reverseHorizontalListIfNeeded(BuildContext context) {
    if (!isArabic()) return false;
    return Directionality.of(context) != TextDirection.rtl;
  }
}
