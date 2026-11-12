import 'package:cleany/core/widgets/sheets.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late BuildContext page;

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) {
            page = context;
            return const SizedBox.expand();
          },
        ),
      ),
    ),
  );

  testWidgets('close hands back its result', (tester) async {
    await pump(tester);
    int? result;
    showSheet<int>(
      page,
      builder: (_, close) =>
          TextButton(onPressed: () => close(7), child: const Text('pick')),
    ).then((v) => result = v);
    await tester.pumpAndSettle();
    await tester.tap(find.text('pick'));
    await tester.pumpAndSettle();
    expect(result, 7);
    expect(find.text('pick'), findsNothing);
  });

  testWidgets('tapping the backdrop closes it, unless locked', (tester) async {
    await pump(tester);
    showSheet<void>(page, builder: (_, _) => const Text('open'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(200, 40));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsNothing);

    showSheet<void>(page, locked: true, builder: (_, _) => const Text('open'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(200, 40));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('showConfirm is true only when confirmed', (tester) async {
    await pump(tester);
    bool? answer;
    showConfirm(
      page,
      title: 'Sure?',
      confirmLabel: 'Yes',
      cancelLabel: 'No',
    ).then((v) => answer = v);
    await tester.pumpAndSettle();
    await tester.tap(find.text('No'));
    await tester.pumpAndSettle();
    expect(answer, isFalse);

    showConfirm(
      page,
      title: 'Sure?',
      confirmLabel: 'Yes',
      cancelLabel: 'No',
    ).then((v) => answer = v);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();
    expect(answer, isTrue);
  });
}
