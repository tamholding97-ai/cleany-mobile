import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/core/widgets/card_deck.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<List<int>> _pump(WidgetTester tester, int n) async {
  final opened = <int>[];
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(isArabic: false),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: CardDeck(
            count: n,
            keyPrefix: 'orders-deck',
            radius: 20,
            card: (context, i, front) => GestureDetector(
              onTap: () => opened.add(i),
              child: Container(
                height: 90,
                color: Colors.white,
                child: Text('Order $i'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return opened;
}

double _dot(WidgetTester tester, int i) =>
    tester.getSize(find.byKey(ValueKey('orders-deck-dot-$i'))).width;

void main() {
  testWidgets('one order: a single card, no dots', (tester) async {
    final opened = await _pump(tester, 1);
    expect(find.text('Order 0'), findsOneWidget);
    expect(find.byKey(const ValueKey('orders-deck-dot-0')), findsNothing);
    await tester.tap(find.text('Order 0'));
    expect(opened, [0]);
  });

  testWidgets('three: a deck with three dots; a swipe moves the active dot', (
    tester,
  ) async {
    await _pump(tester, 3);
    for (var i = 0; i < 3; i++) {
      expect(find.byKey(ValueKey('orders-deck-dot-$i')), findsOneWidget);
    }
    expect(_dot(tester, 0), 24);
    expect(_dot(tester, 1), 12);
    await tester.drag(find.text('Order 0').last, const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(_dot(tester, 0), 12);
    expect(_dot(tester, 1), 24);
  });
}
