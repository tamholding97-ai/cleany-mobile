import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/features/booking/presentation/widgets/form_parts.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The owner's rule: a red * on every required field of the form.
void main() {
  Future<String> label(WidgetTester t, BfLabel w) async {
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(isArabic: false),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: w),
      ),
    );
    final rich = t.widget<RichText>(find.byType(RichText).first);
    return rich.text.toPlainText();
  }

  testWidgets('required: a star; optional: "Optional", no star', (t) async {
    expect(await label(t, const BfLabel('Urgency')), 'Urgency *');
    final opt = await label(t, const BfLabel('Photos', req: false));
    expect(opt.contains('*'), isFalse);
    // "Optional" is its own piece (it wraps whole, no hanging "·").
    expect(find.text('Optional'), findsOneWidget);
    expect(opt.contains('·'), isFalse);
  });
}
