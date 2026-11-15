import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/core/widgets/pills.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// A-10: a booking status the app doesn't know reads "Updated" (or the
/// server's own label), never "Request received".
void main() {
  Future<void> pump(WidgetTester t, String lang, Widget child) => t.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(isArabic: lang == 'ar'),
      locale: Locale(lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: Center(child: child)),
    ),
  );

  testWidgets('English and Arabic, and the server\'s label', (t) async {
    await pump(t, 'en', const StatusPill(status: 'updated'));
    expect(find.text('Updated'), findsOneWidget);
    await pump(t, 'ar', const StatusPill(status: 'updated'));
    expect(find.text('تم التحديث'), findsOneWidget);
    await pump(t, 'en', const StatusPill(status: 'updated', label: 'On hold'));
    expect(find.text('On hold'), findsOneWidget);
  });
}
