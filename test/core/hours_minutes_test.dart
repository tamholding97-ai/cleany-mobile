import 'package:cleany/core/utils/i18n.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// QA B #14: elapsed time reads "2 h 15 min", not "17:35 of 3:00".
void main() {
  Future<BuildContext> ctx(WidgetTester t, String lang) async {
    late BuildContext c;
    await t.pumpWidget(
      MaterialApp(
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            c = context;
            return const SizedBox();
          },
        ),
      ),
    );
    return c;
  }

  testWidgets('English', (t) async {
    final c = await ctx(t, 'en');
    expect(
      c.hoursMinutes(const Duration(hours: 17, minutes: 35)),
      '17 h 35 min',
    );
    expect(c.hoursMinutes(const Duration(hours: 3)), '3 h');
    expect(c.hoursMinutes(const Duration(minutes: 40)), '40 min');
    final l = AppLocalizations.of(c);
    expect(
      l.progressOver('9:05 AM', '17 h 35 min', '3 h'),
      'Started at 9:05 AM · 17 h 35 min so far, over the booked 3 h',
    );
  });

  testWidgets('Arabic', (t) async {
    final c = await ctx(t, 'ar');
    expect(c.hoursMinutes(const Duration(hours: 2, minutes: 5)), '2 س 5 د');
  });
}
