import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/core/widgets/fields.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// QA A7: the keyboard shows Next while another field follows, Done on
/// the last one.
void main() {
  Future<void> pump(WidgetTester t, List<Widget> fields) => t.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(isArabic: false),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: Column(children: fields)),
    ),
  );

  List<TextInputAction?> actions(WidgetTester t) => [
    for (final e in t.widgetList<TextField>(find.byType(TextField)))
      e.textInputAction,
  ];

  testWidgets('Next, Next, Done', (t) async {
    await pump(t, const [
      AppTextInput(placeholder: 'Name'),
      AppTextInput(placeholder: 'Mobile', keyboardType: TextInputType.phone),
      AppTextInput(placeholder: 'Email'),
    ]);
    await t.pump();
    expect(actions(t), [
      TextInputAction.next,
      TextInputAction.next,
      TextInputAction.done,
    ]);
  });

  testWidgets('one field: Done; a page\'s own choice wins', (t) async {
    await pump(t, const [
      AppTextInput(
        placeholder: 'Search',
        textInputAction: TextInputAction.search,
      ),
      AppTextInput(placeholder: 'Code'),
    ]);
    await t.pump();
    expect(actions(t), [TextInputAction.search, TextInputAction.done]);
  });

  testWidgets('Next moves to the next field', (t) async {
    await pump(t, const [
      AppTextInput(placeholder: 'Name'),
      AppTextInput(placeholder: 'Email'),
    ]);
    await t.pump();
    await t.tap(find.byType(TextField).first);
    await t.pump();
    await t.testTextInput.receiveAction(TextInputAction.next);
    await t.pump();
    final second = t.widgetList<TextField>(find.byType(TextField)).last;
    expect(second.focusNode!.hasFocus, isTrue);
  });
}
