import 'package:flutter/widgets.dart';

String? _nonEmptyTrimmed(String? s) {
  if (s == null) return null;
  final t = s.trim();
  return t.isEmpty ? null : t;
}

/// Bilingual UI string: prefers the current locale, then the other language if non-empty.
/// Never returns null; uses whichever side has content when the preferred side is empty.
String localizedText(String? en, String? ar, BuildContext context) {
  final enStr = _nonEmptyTrimmed(en);
  final arStr = _nonEmptyTrimmed(ar);
  final useAr = Localizations.localeOf(context).languageCode == 'ar';
  if (useAr) {
    return arStr ?? enStr ?? '';
  }
  return enStr ?? arStr ?? '';
}
