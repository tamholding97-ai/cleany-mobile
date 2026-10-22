/// Dial codes for picker (flags reuse local SVGs where no country-specific asset exists).
enum CountryCode {
  egypt('+20', 'EG', 'Egypt', 'assets/base/egypt.svg'),
  saudiArabia('+966', 'SA', 'Saudi Arabia', 'assets/base/egypt.svg'),
  uae('+971', 'AE', 'United Arab Emirates', 'assets/base/egypt.svg'),
  qatar('+974', 'QA', 'Qatar', 'assets/base/egypt.svg'),
  kuwait('+965', 'KW', 'Kuwait', 'assets/base/egypt.svg'),
  bahrain('+973', 'BH', 'Bahrain', 'assets/base/egypt.svg'),
  oman('+968', 'OM', 'Oman', 'assets/base/egypt.svg'),
  jordan('+962', 'JO', 'Jordan', 'assets/base/egypt.svg'),
  lebanon('+961', 'LB', 'Lebanon', 'assets/base/egypt.svg'),
  iraq('+964', 'IQ', 'Iraq', 'assets/base/egypt.svg'),
  syria('+963', 'SY', 'Syria', 'assets/base/egypt.svg'),
  palestine('+970', 'PS', 'Palestine', 'assets/base/egypt.svg'),
  yemen('+967', 'YE', 'Yemen', 'assets/base/egypt.svg'),
  sudan('+249', 'SD', 'Sudan', 'assets/base/egypt.svg'),
  tunisia('+216', 'TN', 'Tunisia', 'assets/base/egypt.svg'),
  algeria('+213', 'DZ', 'Algeria', 'assets/base/egypt.svg'),
  morocco('+212', 'MA', 'Morocco', 'assets/base/egypt.svg'),
  libya('+218', 'LY', 'Libya', 'assets/base/egypt.svg'),
  mauritania('+222', 'MR', 'Mauritania', 'assets/base/egypt.svg'),
  somalia('+252', 'SO', 'Somalia', 'assets/base/egypt.svg'),
  djibouti('+253', 'DJ', 'Djibouti', 'assets/base/egypt.svg'),
  comoros('+269', 'KM', 'Comoros', 'assets/base/egypt.svg'),
  usa('+1', 'US', 'USA', 'assets/base/england.svg'),
  uk('+44', 'GB', 'United Kingdom', 'assets/base/england.svg'),
  spain('+34', 'ES', 'Spain', 'assets/base/spain.svg');

  final String code;
  final String isoCode;
  final String name;
  final String flagAsset;

  const CountryCode(this.code, this.isoCode, this.name, this.flagAsset);

  /// Arabic label for pickers (null → show [name] / code only in UI).
  String? get nameAr {
    switch (this) {
      case CountryCode.qatar:
        return 'قطر';
      default:
        return null;
    }
  }

  /// Regional-indicator pair from [isoCode] (e.g. SA → 🇸🇦).
  String get flagEmoji {
    final c = isoCode.toUpperCase();
    if (c.length != 2) return '🏳️';
    const base = 0x1F1E6;
    const letterA = 0x41;
    final a = c.codeUnitAt(0);
    final b = c.codeUnitAt(1);
    if (a < letterA || a > letterA + 25 || b < letterA || b > letterA + 25) {
      return '🏳️';
    }
    return String.fromCharCode(base + (a - letterA)) +
        String.fromCharCode(base + (b - letterA));
  }
}
