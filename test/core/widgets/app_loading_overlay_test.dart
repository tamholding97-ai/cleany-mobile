import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cleany/core/widgets/app_loading_overlay.dart';
import 'package:cleany/core/widgets/icons.dart';
import 'package:cleany/l10n/app_localizations.dart';

void main() {
  Future<int Function()> pumpWithButton(WidgetTester tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Stack(
            children: [
              Center(
                child: TextButton(
                  onPressed: () => taps++,
                  child: const Text('Under'),
                ),
              ),
              const AppLoadingOverlay(),
            ],
          ),
        ),
      ),
    );
    return () => taps;
  }

  testWidgets('blocks taps from the first frame', (tester) async {
    final taps = await pumpWithButton(tester);
    await tester.tap(find.text('Under'), warnIfMissed: false);
    await tester.pump();
    expect(taps(), 0);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('fades in only after a short delay (no flash on quick '
      'actions)', (tester) async {
    await pumpWithButton(tester);
    FadeTransition card() => tester.widget<FadeTransition>(
      find
          .ancestor(
            of: find.byType(Spinner),
            matching: find.byType(FadeTransition),
          )
          .first,
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(card().opacity.value, 0);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 300));
    expect(card().opacity.value, 1);
  });

  testWidgets('tells screen readers it is loading', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpWithButton(tester);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.bySemanticsLabel('Loading…'), findsWidgets);
    semantics.dispose();
  });
}
