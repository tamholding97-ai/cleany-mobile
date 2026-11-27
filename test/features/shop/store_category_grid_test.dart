import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/core/utils/i18n.dart';
import 'package:cleany/features/shop/domain/entities/shop_entities.dart';
import 'package:cleany/features/shop/presentation/widgets/store_category_grid.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/sample_config.dart';

List<ShopCategory> _cats(int n) => [
  for (var i = 0; i < n; i++)
    ShopCategory(
      key: 'c$i',
      name: Bilingual('Cat $i', 'فئة $i'),
      desc: const Bilingual('', ''),
      tint1: 0xFFEEEEEE,
      tint2: 0xFFDDDDDD,
    ),
];

Future<List<String>> _pump(
  WidgetTester tester,
  int n, {
  String lang = 'en',
}) async {
  final opened = <String>[];
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sampleConfigOverride],
      child: MaterialApp(
        theme: AppTheme.light(isArabic: lang == 'ar'),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ListView(
            children: [
              StoreCategoryGrid(categories: _cats(n), onOpen: opened.add),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return opened;
}

Finder get _pages => find.byKey(const Key('store-cats-pages'));
Finder get _dots => find.byKey(const Key('store-cats-dots'));

/// The dots. widths (with their 3 px margins), in reading order.
List<double> _widths(WidgetTester tester) => [
  for (final e
      in find
          .descendant(of: _dots, matching: find.byType(AnimatedContainer))
          .evaluate())
    tester.getSize(find.byWidget(e.widget)).width,
];

void main() {
  testWidgets('8 or fewer: the static grid of two rows, no pages, no dots', (
    tester,
  ) async {
    await _pump(tester, 8);
    expect(find.byType(Wrap), findsOneWidget);
    expect(_pages, findsNothing);
    expect(_dots, findsNothing);
    expect(find.text('Cat 7'), findsOneWidget);
    // Two rows of four.
    final a = tester.getTopLeft(find.text('Cat 0'));
    final b = tester.getTopLeft(find.text('Cat 4'));
    expect(b.dy, greaterThan(a.dy));
    expect(tester.getTopLeft(find.text('Cat 3')).dy, a.dy);
  });

  testWidgets('more than 8: pages of 4×2 swiped sideways, the dots follow', (
    tester,
  ) async {
    final opened = await _pump(tester, 13);
    expect(_pages, findsOneWidget);
    expect(_dots, findsOneWidget);
    expect(_widths(tester), [24, 12]);
    expect(find.text('Cat 7'), findsOneWidget);
    expect(find.text('Cat 8'), findsNothing);
    await tester.drag(_pages, const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Cat 8'), findsOneWidget);
    expect(find.text('Cat 12'), findsOneWidget);
    expect(_widths(tester), [12, 24]);
    await tester.tap(find.text('Cat 9'));
    expect(opened, ['c9']);
  });

  testWidgets('Arabic: the first page on the right, swiped the other way', (
    tester,
  ) async {
    await _pump(tester, 10, lang: 'ar');
    final first = tester.getTopLeft(find.text('فئة 0'));
    final fourth = tester.getTopLeft(find.text('فئة 3'));
    expect(first.dx, greaterThan(fourth.dx));
    // A swipe to the left goes back (nothing before the first page).
    await tester.drag(_pages, const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('فئة 8'), findsNothing);
    await tester.drag(_pages, const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(find.text('فئة 8'), findsOneWidget);
    expect(_widths(tester), [12, 24]);
  });
}
