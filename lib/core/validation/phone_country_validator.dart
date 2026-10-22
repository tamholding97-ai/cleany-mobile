import 'package:get/get.dart';

import 'package:Cleany/core/enum/country_code.dart';

/// National number validation (digits only, **without** country dial code).
abstract class PhoneCountryValidator {
  PhoneCountryValidator._();

  /// `null` if valid; otherwise a user-facing error string.
  static String? validateNationalNumber(CountryCode country, String digits) {
    final d = digits.trim();
    if (d.isEmpty) return null;

    switch (country) {
      case CountryCode.egypt:
        if (!RegExp(r'^1\d{9}$').hasMatch(d)) {
          return 'Egypt: enter 10 digits starting with 1.'.tr;
        }
        return null;
      case CountryCode.saudiArabia:
        if (!RegExp(r'^5\d{8}$').hasMatch(d)) {
          return 'Saudi Arabia: enter 9 digits starting with 5.'.tr;
        }
        return null;
      case CountryCode.uae:
        if (!RegExp(r'^5\d{8}$').hasMatch(d)) {
          return 'UAE: enter 9 digits starting with 5.'.tr;
        }
        return null;
      case CountryCode.kuwait:
        if (!RegExp(r'^[56]\d{7}$').hasMatch(d)) {
          return 'Kuwait: enter 8 digits starting with 5 or 6.'.tr;
        }
        return null;
      case CountryCode.qatar:
        if (!RegExp(r'^[3567]\d{7}$').hasMatch(d)) {
          return 'Qatar: enter 8 digits starting with 3, 5, 6, or 7.'.tr;
        }
        return null;
      default:
        if (!RegExp(r'^\d{7,15}$').hasMatch(d)) {
          return 'Enter a valid phone number (7–15 digits).'.tr;
        }
        return null;
    }
  }
}
