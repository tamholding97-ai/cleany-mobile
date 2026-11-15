import 'package:cleany/core/widgets/word_safe_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// A tile name never breaks inside a word at 360 dp / text 1.3 (QA r5:
/// "Resident ial").
void main() {
  testWidgets('a word wider than the box makes the text smaller', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    const style = TextStyle(fontSize: 13);
    await t.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox(
            width: 60,
            child: WordSafeText('Residential Cleaning', style: style),
          ),
        ),
      ),
    );
    final text = t.widget<Text>(find.byType(Text));
    expect(text.style!.fontSize, lessThan(13));
    expect(text.maxLines, 2);
    // Each word now fits its line: no word wider than the box.
    final tp = TextPainter(
      text: TextSpan(text: 'Residential', style: text.style),
      textDirection: TextDirection.ltr,
      textScaler: const TextScaler.linear(1.3),
    )..layout();
    expect(tp.width, lessThanOrEqualTo(60.01));
  });

  testWidgets('words that fit keep their size', (t) async {
    await t.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox(
            width: 300,
            child: WordSafeText(
              'Deep Cleaning',
              style: TextStyle(fontSize: 13),
            ),
          ),
        ),
      ),
    );
    expect(t.widget<Text>(find.byType(Text)).style!.fontSize, 13);
  });

  // QA A8: the Home tiles had mixed sizes, each name fitted on its own.
  testWidgets('one size for a set of names: the smallest one needs', (t) async {
    const style = TextStyle(fontSize: 13);
    late double shared, longOne;
    await t.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            shared = WordSafeText.fitSize(
              context,
              const ['Pest Control', 'Residential Cleaning', 'AC'],
              style,
              60,
            );
            longOne = WordSafeText.fitSize(
              context,
              const ['Residential Cleaning'],
              style,
              60,
            );
            return const SizedBox();
          },
        ),
      ),
    );
    expect(shared, lessThan(13));
    expect(shared, longOne);
  });
}
