import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/core/widgets/fields.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The keyboard stays with the fields: a tap on another field keeps it up,
/// a button's first tap while a field is focused isn't swallowed, and a tap
/// elsewhere closes it when the finger lifts (the partner app's bug: an
/// app-wide tap handler closed it ~150 ms after it opened).
void main() {
  Future<({TextEditingController a, TextEditingController b, List<int> taps})>
  pump(WidgetTester t) async {
    final a = TextEditingController(), b = TextEditingController();
    final taps = <int>[];
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(isArabic: false),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                AppTextInput(key: const Key('a'), controller: a),
                const SizedBox(height: 20),
                AppTextInput(key: const Key('b'), controller: b),
                const SizedBox(height: 20),
                TextButton(
                  onPressed: () => taps.add(1),
                  child: const Text('Go'),
                ),
                const SizedBox(height: 200, width: 300),
              ],
            ),
          ),
        ),
      ),
    );
    return (a: a, b: b, taps: taps);
  }

  bool focused(WidgetTester t, String key) => t
      .widget<EditableText>(
        find.descendant(
          of: find.byKey(Key(key)),
          matching: find.byType(EditableText),
        ),
      )
      .focusNode
      .hasFocus;

  testWidgets('a second field takes the focus; nothing closes it', (t) async {
    await pump(t);
    await t.tap(find.byKey(const Key('a')));
    await t.pump(const Duration(milliseconds: 300));
    expect(focused(t, 'a'), isTrue);
    await t.tap(find.byKey(const Key('b')));
    await t.pump(const Duration(milliseconds: 300));
    expect(focused(t, 'b'), isTrue);
    expect(t.testTextInput.isVisible, isTrue);
  });

  testWidgets('a button\'s first tap while a field is focused works', (
    t,
  ) async {
    final x = await pump(t);
    await t.tap(find.byKey(const Key('a')));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.text('Go'));
    await t.pump();
    expect(x.taps, [1]);
    // And the field let go once the finger lifted.
    expect(focused(t, 'a'), isFalse);
  });
}
