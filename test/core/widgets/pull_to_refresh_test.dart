import 'package:cleany/core/widgets/screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every data screen's scroll takes `onRefresh`: pulling down calls it.
void main() {
  testWidgets('pulling down the screen refreshes it', (t) async {
    var refreshed = 0;
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              AppScroll(
                onRefresh: () async => refreshed++,
                children: const [SizedBox(height: 200, child: Text('rows'))],
              ),
            ],
          ),
        ),
      ),
    );
    await t.fling(find.text('rows'), const Offset(0, 400), 1000);
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(refreshed, 1);
  });

  testWidgets('a form (no onRefresh) has no pull to refresh', (t) async {
    await t.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(children: [AppScroll(children: [Text('form')])]),
        ),
      ),
    );
    expect(find.byType(RefreshIndicator), findsNothing);
  });
}
