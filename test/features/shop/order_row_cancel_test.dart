import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/features/shop/data/repositories/api_shop_repository.dart';
import 'package:cleany/features/shop/presentation/widgets/shop_parts.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/sample_config.dart';

/// C144: the orders list row says who cancelled and why, as the page does.
void main() {
  for (final (lang, by) in [
    ('en', 'Cancelled by Cleany'),
    ('ar', 'ألغته كليني'),
  ]) {
    testWidgets('$lang: the row has the reason', (t) async {
      t.view.physicalSize = const Size(2400, 1600);
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      final o = shopOrderFromJson({
        'id': 'o1',
        'ref': 'CS-2026-0150',
        'status': 'cancelled',
        'delivery': {'type': 'window', 'day': '2026-11-20', 'slot': 'w18'},
        'address': {'street': 'Porto Arabia Drive'},
        'total': 38,
        'payment': {'method': 'cash', 'status': 'void'},
        'times': {
          'placed': '2026-11-15T11:53:30Z',
          'cancelled': '2026-11-15T11:57:37Z',
        },
        'cancel': {'by': 'cleany', 'reason': 'Out of stock'},
        'items': [
          {'productId': 'p1', 'name': 'Glass Cleaner', 'price': 19, 'qty': 2},
        ],
      });
      await t.pumpWidget(
        ProviderScope(
          overrides: [sampleConfigOverride],
          child: MaterialApp(
            locale: Locale(lang),
            theme: AppTheme.light(isArabic: lang == 'ar'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: OrderRow(order: o, onOpen: () {}),
            ),
          ),
        ),
      );
      await t.pump();
      final row = find.byWidgetPredicate(
        (w) =>
            w is Text &&
            '${w.data ?? w.textSpan?.toPlainText()}'.contains(by) &&
            '${w.data ?? w.textSpan?.toPlainText()}'.contains('Out of stock'),
      );
      expect(row, findsOneWidget);
    });
  }
}
