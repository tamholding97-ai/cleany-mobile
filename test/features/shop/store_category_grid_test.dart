import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/core/utils/i18n.dart';
import 'package:cleany/features/shop/domain/entities/shop_entities.dart';
import 'package:cleany/features/shop/presentation/widgets/store_category_grid.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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

Finder get _scroll => find.byKey(const Key('store-cats-scroll'));
Finder get _indicator => find.byKey(const Key('store-cats-indicator'));

Alignment _thumb(WidgetTester tester) {
  final align = tester.widget<Align>(
    find.descendant(of: _indicator, matching: find.byType(Align)),
  );
  return (align.alignment as AlignmentDirectional).resolve(
    Directionality.of(tester.element(_indicator)),
  );
}

void main() {
  testWidgets('6 or fewer: the static grid, no scroll, no indicator', (
    tester,
  ) async {
    await _pump(tester, 6);
    expect(find.byType(Wrap), findsOneWidget);
    expect(_scroll, findsNothing);
    expect(_indicator, findsNothing);
    expect(find.text('Cat 5'), findsOneWidget);
  });

  testWidgets('more than 6: two rows scrolling sideways, next column peeks, '
      'indicator follows', (tester) async {
    final opened = await _pump(tester, 10);
    expect(find.byType(Wrap), findsNothing);
    expect(_scroll, findsOneWidget);
    expect(_indicator, findsOneWidget);

    // Two rows: Cat 0 above Cat 1, Cat 2 to the right of Cat 0.
    final c0 = tester.getTopLeft(find.text('Cat 0'));
    final c1 = tester.getTopLeft(find.text('Cat 1'));
    final c2 = tester.getTopLeft(find.text('Cat 2'));
    expect(c1.dy, greaterThan(c0.dy));
    expect(c2.dx, greaterThan(c0.dx));

    // The fourth column (Cat 6) starts before the edge: it peeks.
    final screenW =
        tester.view.physicalSize.width / tester.view.devicePixelRatio;
    final col5 = tester.getRect(
      find
          .ancestor(of: find.text('Cat 6'), matching: find.byType(SizedBox))
          .first,
    );
    expect(col5.left, lessThan(screenW));
    expect(col5.right, greaterThan(screenW));

    expect(_thumb(tester).x, -1);
    await tester.drag(_scroll, const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(_thumb(tester).x, closeTo(1, 0.01));

    await tester.tap(find.text('Cat 9'));
    await tester.pumpAndSettle();
    expect(opened, ['c9']);
  });

  testWidgets('RTL: starts on the right and the thumb starts right', (
    tester,
  ) async {
    await _pump(tester, 8, lang: 'ar');
    final c0 = tester.getTopLeft(find.text('فئة 0'));
    final c2 = tester.getTopLeft(find.text('فئة 2'));
    expect(c2.dx, lessThan(c0.dx));
    expect(_thumb(tester).x, 1);
    await tester.drag(_scroll, const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(_thumb(tester).x, closeTo(-1, 0.01));
  });
}
