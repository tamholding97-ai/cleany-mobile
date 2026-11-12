import 'package:intl/intl.dart';

/// Dates and times in 0–9 in both languages, as the app's prices,
/// distances and counts are: in Arabic only the month names and ص / م
/// change, never the digits (intl writes ٠–٩ for Arabic by default).
extension WesternDigits on DateFormat {
  DateFormat get westernDigits => this..useNativeDigits = false;
}
