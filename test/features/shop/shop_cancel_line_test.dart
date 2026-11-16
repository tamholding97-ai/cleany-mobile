import 'package:cleany/features/shop/data/repositories/api_shop_repository.dart';
import 'package:cleany/features/shop/presentation/widgets/shop_text.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// C144: a cancelled Shop order says who cancelled it and why.
void main() {
  Map<String, dynamic> order(Map<String, dynamic> cancel) => {
    'id': 'o1',
    'ref': 'CS-2026-0150',
    'status': 'cancelled',
    'delivery': {'type': 'window', 'day': '2026-11-20', 'slot': 'w18'},
    'address': {'street': 'Porto Arabia Drive'},
    'total': 38,
    'payment': {'method': 'cash', 'status': 'void'},
    'times': {'placed': '2026-11-15T11:53:30Z'},
    'cancel': cancel,
  };

  for (final (lang, you, cleany) in [
    ('en', 'Cancelled by you', 'Cancelled by Cleany'),
    ('ar', 'ألغيته أنت', 'ألغته كليني'),
  ]) {
    testWidgets('$lang: by you / by Cleany · reason', (t) async {
      late BuildContext c;
      await t.pumpWidget(
        MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              c = context;
              return const SizedBox();
            },
          ),
        ),
      );
      final mine = shopOrderFromJson(
        order({'by': 'you', 'reason': null, 'at': '2026-11-15T11:57:37Z'}),
      );
      expect(c.cancelLine(mine), you);
      final theirs = shopOrderFromJson(
        order({'by': 'cleany', 'reason': 'Out of stock', 'at': null}),
      );
      expect(c.cancelLine(theirs), startsWith('$cleany · '));
      expect(c.cancelLine(theirs), contains('Out of stock'));
      expect(c.cancelLine(shopOrderFromJson(order({}))), isNull);
    });
  }
}
