import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/core/widgets/fields.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The keyboard bug's root cause (found in the partner app, the same
/// fields): CssBox changed its widget tree when an input's shadows gained
/// or lost an outer one (the focus ring), so the TextField inside was made
/// again on focus. The old one closed the keyboard connection; the new,
/// focused one never opened one: gold border, no keyboard, typing lost.
void main() {
  testWidgets('Next keeps the keyboard and typing lands in the next field; '
      'a tap on a box edge focuses with the keyboard', (tester) async {
    final a = FocusNode(), b = FocusNode();
    addTearDown(a.dispose);
    addTearDown(b.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(isArabic: false),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: AutofillGroup(
              child: Column(
                children: [
                  AppTextInput(
                    focusNode: a,
                    placeholder: 'first',
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  PasswordInput(focusNode: b),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    final input = tester.testTextInput;
    Future<void> settle() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    // The field's own State survives focus: never made again.
    final before = tester.state(find.byType(EditableText).first);
    await tester.tap(find.byType(EditableText).first);
    await settle();
    expect(a.hasFocus, isTrue);
    expect(input.isVisible, isTrue);
    expect(
      identical(tester.state(find.byType(EditableText).first), before),
      isTrue,
      reason: 'the focused field is the same one (not rebuilt)',
    );

    // Next: the password field, keyboard still up and typing lands there.
    await input.receiveAction(TextInputAction.next);
    await settle();
    expect(b.hasFocus, isTrue);
    expect(input.hasAnyClients, isTrue, reason: 'B is connected');
    expect(input.isVisible, isTrue, reason: 'the keyboard stays up');
    input.enterText('secret12');
    await tester.pump();
    expect(
      tester
          .widget<EditableText>(find.byType(EditableText).last)
          .controller
          .text,
      'secret12',
    );

    // A tap on the first field's box edge (not its text line) focuses it,
    // keyboard up.
    final boxA = tester.getRect(find.byType(AppTextInput).first);
    await tester.tapAt(Offset(boxA.center.dx, boxA.top + 5));
    await settle();
    expect(a.hasFocus, isTrue);
    expect(input.hasAnyClients, isTrue);
    expect(input.isVisible, isTrue);
  });

  for (final where in ['the text line', 'the box padding']) {
    testWidgets('the first tap on a fresh screen opens the keyboard and '
        'nothing hides it ($where)', (tester) async {
      final a = FocusNode();
      addTearDown(a.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(isArabic: false),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [AppTextInput(focusNode: a, placeholder: 'first')],
              ),
            ),
          ),
        ),
      );
      final input = tester.testTextInput;
      input.log.clear();
      if (where == 'the text line') {
        await tester.tap(find.byType(EditableText));
      } else {
        final box = tester.getRect(find.byType(AppTextInput));
        await tester.tapAt(Offset(box.left + 8, box.bottom - 6));
      }
      // Well past the ~130 ms when the device saw HIDE_SOFT_INPUT.
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(a.hasFocus, isTrue);
      expect(input.isVisible, isTrue);
      final calls = [for (final c in input.log) c.method];
      expect(calls, contains('TextInput.show'));
      expect(
        calls.skipWhile((m) => m != 'TextInput.show'),
        isNot(contains('TextInput.hide')),
        reason: 'the focusing tap is not "outside"',
      );
      expect(calls, isNot(contains('TextInput.clearClient')));
    });
  }
}
