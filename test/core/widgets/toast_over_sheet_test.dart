import 'package:cleany/core/widgets/sheets.dart';
import 'package:cleany/core/widgets/toast.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a toast raised while a sheet is open shows over the sheet', (
    tester,
  ) async {
    late BuildContext page;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => AppOverlayLayer(child: child!),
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
    showSheet<void>(
      page,
      builder: (_, _) => const SizedBox(height: 600, child: Text('sheet')),
    );
    await tester.pumpAndSettle();

    AppToast.show('No internet connection');
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('No internet connection'), findsOneWidget);

    // It goes by itself (2.3s, then .25s out), and the sheet stays.
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('No internet connection'), findsNothing);
    expect(find.text('sheet'), findsOneWidget);
  });
}
