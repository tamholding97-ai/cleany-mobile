import 'package:cleany/core/theme/app_icons.dart';
import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/core/widgets/photo_picker.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every photo picker: one "+" box, a sheet for where from, square boxes
/// up to the limit with the "+" last while there's room, and "N of max".
Future<void> _pump(WidgetTester t, Widget child, {String lang = 'en'}) =>
    t.pumpWidget(
      MaterialApp(
        locale: Locale(lang),
        theme: AppTheme.light(isArabic: lang == 'ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    );

Finder _plus() => find.byWidgetPredicate(
  (w) => w.runtimeType.toString() == 'Ic' && '$w'.contains('plus'),
);

void main() {
  testWidgets('empty: one + box, no separate buttons; + opens the sheet', (
    t,
  ) async {
    await _pump(t, PhotoPicker(onChanged: (_) {}));
    expect(find.text('Take a photo'), findsNothing);
    expect(find.text('Choose photos'), findsNothing);
    expect(find.bySemanticsLabel('Add a photo'), findsOneWidget);

    await t.tap(find.bySemanticsLabel('Add a photo'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 700));
    expect(find.text('Camera'), findsOneWidget);
    expect(find.text('Gallery'), findsOneWidget);
    // Photos only for a support request.
    expect(find.text('Video'), findsNothing);
  });

  testWidgets('the sheet offers Camera and Gallery only (no video); in Arabic too', (t) async {
    late BuildContext ctx;
    await _pump(
      t,
      Builder(
        builder: (c) {
          ctx = c;
          return const SizedBox();
        },
      ),
      lang: 'ar',
    );
    showMediaSourceSheet(ctx);
    await t.pump();
    await t.pump(const Duration(milliseconds: 700));
    expect(find.text('الكاميرا'), findsOneWidget);
    expect(find.text('المعرض'), findsOneWidget);
    expect(find.text('فيديو'), findsNothing);
  });

  testWidgets('below the limit the + box is last; at the limit it goes', (
    t,
  ) async {
    Widget boxes(int n, int max) => PickBoxes(
      items: [for (var i = 0; i < n; i++) const ColoredBox(color: Colors.red)],
      canAdd: n < max,
      onAdd: () {},
      counter: '$n of $max',
    );
    await _pump(t, boxes(2, 4));
    expect(find.bySemanticsLabel('Add a photo'), findsOneWidget);
    expect(find.text('2 of 4'), findsOneWidget);
    await _pump(t, boxes(4, 4));
    expect(find.bySemanticsLabel('Add a photo'), findsNothing);
    expect(find.text('4 of 4'), findsOneWidget);
    expect(_plus(), findsNothing);
    expect(AppIcon.plus, isNotNull);
  });
}
