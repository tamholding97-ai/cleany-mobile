import 'i18n.dart';

/// The local 8 digits of a Qatar number as typed or stored: Arabic digits
/// read, spaces and signs dropped, a leading `974` / `00974` (with or
/// without `+` and spaces) removed.
String qatarLocalDigits(Object? input) {
  var d = latinDigits('${input ?? ''}').replaceAll(RegExp(r'\D'), '');
  if (d.length == 11 && d.startsWith('974')) d = d.substring(3);
  if (d.length == 13 && d.startsWith('00974')) d = d.substring(5);
  return d;
}

/// A Qatar mobile: 8 digits starting with 3, 5, 6 or 7.
bool isQatarMobile(Object? input) =>
    RegExp(r'^[3567]\d{7}$').hasMatch(qatarLocalDigits(input));

/// `+974 5512 3456`, or null when it isn't a Qatar mobile.
String? normQatarMobile(Object? input) {
  final d = qatarLocalDigits(input);
  return isQatarMobile(d) ? formatPhone(d) : null;
}
