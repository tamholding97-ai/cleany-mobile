import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/core/widgets/icons.dart';
import 'package:cleany/core/widgets/toast.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// A failed write's toast (owner, 17 Nov): the app's toast, in the app's
/// language, and only one when the screen shows its own.
void main() {
  Future<void> app(WidgetTester t, String lang) => t.pumpWidget(
    MaterialApp(
      locale: Locale(lang),
      theme: AppTheme.light(isArabic: lang == 'ar'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => AppOverlayLayer(child: child!),
      home: const Scaffold(body: SizedBox()),
    ),
  );

  Future<void> done(WidgetTester t) async {
    await t.pump(const Duration(seconds: 5));
    await t.pumpWidget(const SizedBox());
  }

  testWidgets('the server\'s message shows', (t) async {
    await app(t, 'en');
    AppToast.errorUnlessShown('This mobile number already has an account.');
    await t.pump(const Duration(milliseconds: 400));
    await t.pump(const Duration(milliseconds: 400));
    expect(
      find.text('This mobile number already has an account.'),
      findsOneWidget,
    );
    await done(t);
  });

  for (final (lang, text) in [
    ('en', 'No internet connection'),
    ('ar', 'لا يوجد اتصال بالإنترنت'),
  ]) {
    testWidgets('$lang: offline', (t) async {
      await app(t, lang);
      final l = await AppLocalizations.delegate.load(Locale(lang));
      AppToast.errorUnlessShown('No internet connection');
      await t.pump(const Duration(milliseconds: 400));
      await t.pump(const Duration(milliseconds: 400));
      expect(l.noInternet, text);
      expect(find.text(text), findsOneWidget);
      await done(t);
    });
  }

  testWidgets('the screen\'s own toast right after: only that one', (t) async {
    await app(t, 'en');
    AppToast.errorUnlessShown('Server says no');
    AppToast.show('That time was just taken', icon: AppIcon.warning);
    await t.pump(const Duration(milliseconds: 400));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Server says no'), findsNothing);
    expect(find.text('That time was just taken'), findsOneWidget);
    await done(t);
  });
}
