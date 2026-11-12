import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cleany/core/utils/app_message.dart';
import 'package:cleany/l10n/app_localizations.dart';

/// The app's own fallback messages follow the member's language; the
/// server's (already translated) pass through.
void main() {
  Future<BuildContext> ctx(WidgetTester tester, String lang) async {
    late BuildContext c;
    await tester.pumpWidget(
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

  testWidgets('Arabic: the fallbacks in Arabic', (tester) async {
    final c = await ctx(tester, 'ar');
    expect(
      localizedAppMessage(c, 'No internet connection'),
      isNot(contains('internet')),
    );
    expect(
      localizedAppMessage(c, 'Something went wrong'),
      isNot(contains('wrong')),
    );
    expect(
      localizedAppMessage(c, 'Request timed out'),
      isNot(contains('timed')),
    );
  });

  testWidgets("the server's own message is left as it is", (tester) async {
    final c = await ctx(tester, 'ar');
    expect(localizedAppMessage(c, 'العرض غير متاح'), 'العرض غير متاح');
  });
}
