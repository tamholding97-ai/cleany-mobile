import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/features/shop/data/repositories/sample_shop_repository.dart';
import 'package:cleany/features/shop/domain/entities/shop_entities.dart';
import 'package:cleany/features/shop/presentation/widgets/shop_order_tracker.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

ShopOrder _order(String id, String status, {String? label, String? driver}) {
  final t = DateTime.utc(2026, 11, 20, 8);
  return ShopOrder(
    id: id,
    ref: 'CS-2026-$id',
    items: const [],
    subtotal: 100,
    fee: 0,
    total: 100,
    delivery: OrderDelivery(
      isVisit: false,
      from: t,
      to: t.add(const Duration(hours: 4)),
      fee: 0,
    ),
    address: shopSampleAddresses.first,
    payment: const OrderPayment(
      method: ShopPay.cash,
      status: 'due',
      amount: 100,
    ),
    status: status,
    history: const [],
    placedAt: t,
    statusLabel: label,
    driverName: driver,
  );
}

class _Orders extends Notifier<List<ShopOrder>?> {
  @override
  List<ShopOrder>? build() => null;

  void set(List<ShopOrder>? v) => state = v;
}

final _orders = NotifierProvider<_Orders, List<ShopOrder>?>(_Orders.new);

void main() {
  for (final lang in ['en', 'ar']) {
    Future<(ProviderContainer, AppLocalizations)> pump(
      WidgetTester t,
      List<ShopOrder>? orders,
    ) async {
      t.view.physicalSize = const Size(360, 740) * 3;
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      late ProviderContainer c;
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            shopTrackerOrdersProvider.overrideWith((ref) => ref.watch(_orders)),
          ],
          child: Builder(
            builder: (context) {
              c = ProviderScope.containerOf(context);
              return MaterialApp(
                locale: Locale(lang),
                theme: AppTheme.light(isArabic: lang == 'ar'),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: const TextScaler.linear(1.3)),
                  child: child!,
                ),
                home: const Scaffold(
                  body: Align(
                    alignment: Alignment.bottomCenter,
                    child: ShopOrderTracker(visible: true),
                  ),
                ),
              );
            },
          ),
        ),
      );
      c.read(_orders.notifier).set(orders);
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      return (c, await AppLocalizations.delegate.load(Locale(lang)));
    }

    testWidgets('$lang: no live order, no bar', (t) async {
      final (c, l) = await pump(t, [_order('1', ShopStatus.delivered)]);
      expect(find.text(l.spTrack), findsNothing);
      expect(c.read(shopTrackerInsetProvider), 0);
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('$lang: a live order shows the API label; delivered → '
        'green, then hides', (t) async {
      final (c, l) = await pump(t, [
        _order('1', ShopStatus.out, label: 'Out for delivery', driver: 'Ali'),
      ]);
      expect(find.text('Out for delivery · Ali'), findsOneWidget);
      expect(find.text(l.spTrack), findsOneWidget);
      expect(c.read(shopTrackerInsetProvider), ShopOrderTracker.inset);
      expect(t.takeException(), isNull);
      c.read(_orders.notifier).set([_order('1', ShopStatus.delivered)]);
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      expect(find.text('${l.spStDelivered} ✓'), findsOneWidget);
      await t.pump(const Duration(seconds: 3));
      await t.pump(const Duration(milliseconds: 500));
      expect(find.text('${l.spStDelivered} ✓'), findsNothing);
      expect(c.read(shopTrackerInsetProvider), 0);
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('$lang: a cancelled order just hides', (t) async {
      final (c, l) = await pump(t, [_order('1', ShopStatus.confirmed)]);
      expect(find.text(l.spTrack), findsOneWidget);
      c.read(_orders.notifier).set([_order('1', ShopStatus.cancelled)]);
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      expect(find.text(l.spTrack), findsNothing);
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('$lang: two live orders → "2 orders in progress"', (t) async {
      final (_, l) = await pump(t, [
        _order('1', ShopStatus.confirmed),
        _order('2', ShopStatus.placed),
      ]);
      expect(find.text(l.spOrdersInProgress(2)), findsOneWidget);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    });
  }

  test('four steps: Placed, Confirmed, On the way, Delivered', () {
    expect(shopTrackerStep(ShopStatus.placed), 0);
    expect(shopTrackerStep(ShopStatus.packed), 1);
    expect(shopTrackerStep(ShopStatus.out), 2);
    expect(shopTrackerStep(ShopStatus.delivered), 3);
  });
}
