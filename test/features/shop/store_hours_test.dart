import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/core/utils/i18n.dart';
import 'package:cleany/features/shop/domain/entities/shop_entities.dart';
import 'package:cleany/features/shop/presentation/pages/shop_stores_grid_page.dart';
import 'package:cleany/features/shop/presentation/widgets/store_parts.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/sample_config.dart';

/// Today in Qatar at [h]:[m], as an instant.
DateTime _qatar(int h, [int m = 0, int days = 0]) {
  final q = DateTime.now().toUtc().add(const Duration(hours: 3));
  return DateTime.utc(q.year, q.month, q.day + days, h - 3, m);
}

Storefront _s({bool open = true, DateTime? opensAt, DateTime? closesAt}) =>
    Storefront(
      id: 's',
      name: const Bilingual('Lulu', 'لولو'),
      open: open,
      opensAt: opensAt,
      closesAt: closesAt,
      etaMin: 20,
      etaMax: 30,
      deliveryFee: 5,
    );

Future<void> _pump(WidgetTester tester, Widget child, DateTime now) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sampleConfigOverride,
        shopNowProvider.overrideWith((ref) => Stream.value(now)),
      ],
      child: MaterialApp(
        theme: AppTheme.light(isArabic: false),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Center(child: SizedBox(width: 360, child: child)),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  final now = _qatar(15);

  testWidgets('closed: when it opens (row and tile)', (tester) async {
    final s = _s(open: false, opensAt: _qatar(7, 0, 1));
    await _pump(tester, StoreRow(store: s, onOpen: () {}), now);
    expect(find.text('Opens tomorrow at 7:00 AM'), findsOneWidget);
    await _pump(tester, StoreTile(store: s, onOpen: () {}), now);
    expect(find.text('Opens tomorrow at 7:00 AM'), findsOneWidget);
  });

  testWidgets('open, closing within the hour: "Closes at" in amber', (
    tester,
  ) async {
    final s = _s(closesAt: _qatar(15, 40));
    await _pump(tester, StoreRow(store: s, onOpen: () {}), now);
    expect(find.text('Closes at 3:40 PM'), findsOneWidget);
    await _pump(tester, StoreTile(store: s, onOpen: () {}), now);
    expect(find.text('Closes at 3:40 PM'), findsOneWidget);
  });

  testWidgets('open, closing later: nothing extra', (tester) async {
    final s = _s(closesAt: _qatar(22));
    await _pump(tester, StoreRow(store: s, onOpen: () {}), now);
    expect(find.textContaining('Closes at'), findsNothing);
    expect(find.textContaining('Opens'), findsNothing);
  });

  testWidgets('its closing time passed: closed without a new read', (
    tester,
  ) async {
    final s = _s(closesAt: _qatar(14));
    await _pump(tester, StoreRow(store: s, onOpen: () {}), now);
    expect(find.text('Closed'), findsWidgets);
  });

  testWidgets('the store page status line', (tester) async {
    late BuildContext ctx;
    await _pump(
      tester,
      Builder(
        builder: (c) {
          ctx = c;
          return const SizedBox();
        },
      ),
      now,
    );
    final until = storeStatusLine(ctx, _s(closesAt: _qatar(22)), now);
    expect(until.text, 'Open · until 10:00 PM');
    expect(storeStatusLine(ctx, _s(), now).text, 'Open');
    expect(
      storeStatusLine(ctx, _s(open: false, opensAt: _qatar(7, 0, 1)), now).text,
      'Closed · opens tomorrow 7:00 AM',
    );
  });

  test('open at a time: the server\'s flag moved on by its own times', () {
    expect(storeOpenAt(_s(closesAt: _qatar(16)), now), isTrue);
    expect(storeOpenAt(_s(closesAt: _qatar(14)), now), isFalse);
    expect(storeOpenAt(_s(open: false, opensAt: _qatar(14)), now), isTrue);
    expect(
      storeOpenAt(_s(open: false, opensAt: _qatar(7, 0, 1)), now),
      isFalse,
    );
    expect(storeOpenAt(_s(open: false), now), isFalse);
  });
}
