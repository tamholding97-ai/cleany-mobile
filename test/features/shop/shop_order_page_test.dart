import 'dart:typed_data';

import 'package:cleany/app/providers/private_file_provider.dart';
import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/core/widgets/photo_picker.dart';
import 'package:cleany/features/shop/data/repositories/api_shop_repository.dart';
import 'package:cleany/features/shop/domain/entities/shop_entities.dart';
import 'package:cleany/features/shop/presentation/pages/shop_order_page.dart';
import 'package:cleany/features/shop/presentation/viewmodels/shop_store.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/sample_config.dart';

// A 1×1 PNG, for the private photos.
final _png = Uint8List.fromList(const [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, //
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
  0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

// The spec's `ShopOrderDetail`, as the QA orders CS-2026-0142/0144 had it.
Map<String, dynamic> _order(Map<String, dynamic> over) => {
  'id': 'o142',
  'ref': 'CS-2026-0142',
  'status': 'out_for_delivery',
  'delivery': {
    'type': 'window',
    'day': '2099-11-21',
    'slot': 'w14',
    'visit': null,
  },
  'address': {
    'street': 'Al Sadd St',
    'building': 'Tower 3',
    'area': {'key': 'al_sadd', 'name': 'Al Sadd'},
  },
  'subtotal': 16,
  'fee': 10,
  'total': 26,
  'payment': {'method': 'cash', 'status': 'due', 'amount': 26},
  'times': {
    'placed': '2026-11-15T06:00:00.000Z',
    'accepted': '2026-11-15T06:20:00.000Z',
    'packed': '2026-11-15T07:00:00.000Z',
    'out': '2026-11-15T08:00:00.000Z',
  },
  'can': {'cancel': false},
  'items': [
    {
      'productId': 'p1',
      'name': 'All-Purpose Degreaser',
      'size': '750 ml',
      'price': 16,
      'qty': 1,
      'total': 16,
    },
  ],
  ...over,
};

class _Store extends ShopStore {
  _Store(this.order);

  final ShopOrder order;

  @override
  Future<ShopData> build() async => ShopData(
    catalog: shopCatalogFromJson(const {}),
    cart: ShopCart.empty,
    windowQuote: ShopCart.empty,
    visitQuote: ShopCart.empty,
    delivery: const DeliveryOptions(days: []),
    orders: [order],
    signedIn: true,
  );
}

Future<void> _open(WidgetTester tester, Map<String, dynamic> json) async {
  tester.view.physicalSize = const Size(1200, 4000);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final o = shopOrderFromJson(json);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sampleConfigOverride,
        shopStoreProvider.overrideWith(() => _Store(o)),
        privateImageProvider.overrideWith((ref, url) => MemoryImage(_png)),
      ],
      child: MaterialApp(
        theme: AppTheme.light(isArabic: false),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ShopOrderPage(id: o.id),
      ),
    ),
  );
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('on its way: the driver and the minutes left', (tester) async {
    await _open(
      tester,
      _order({
        'driver': {'name': 'Ana Reyes', 'phone': null, 'plate': null},
        'tracking': {'phase': 'driving', 'etaMin': 14},
      }),
    );
    expect(find.text('Ana Reyes is on the way · about 14 min'), findsOneWidget);
    expect(find.textContaining('Delivered by Ana Reyes to'), findsOneWidget);
    expect(find.textContaining('the Cleany team'), findsNothing);
    // "Order confirmed" at the time it was accepted, not the window.
    expect(find.textContaining('9:20'), findsOneWidget);
  });

  testWidgets('no driver yet: neutral "Delivered to", no driver row', (
    tester,
  ) async {
    await _open(tester, _order({'driver': null, 'tracking': null}));
    expect(find.textContaining('is on the way'), findsNothing);
    expect(find.textContaining('the Cleany team'), findsNothing);
    expect(find.textContaining('Delivered to '), findsOneWidget);
  });

  testWidgets('delivered, payment due: photos and the amount due', (
    tester,
  ) async {
    await _open(
      tester,
      _order({
        'status': 'delivered',
        'driver': {'name': 'Ana Reyes'},
        'times': {
          'placed': '2026-11-15T06:00:00.000Z',
          'delivered': '2026-11-15T09:00:00.000Z',
        },
        'deliveryPhotos': [
          {'id': 'f1', 'url': '/api/v1/shop/orders/o142/files/f1'},
          {'id': 'f2', 'url': '/api/v1/shop/orders/o142/files/f2'},
        ],
      }),
    );
    expect(find.text('Delivery photos'), findsOneWidget);
    expect(find.byType(PhotoGrid), findsOneWidget);
    expect(find.textContaining('Payment due QAR 26'), findsWidgets);
    expect(find.text('Cash on delivery'), findsNothing);
    // The photos' fade-in.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('cancelled: the reason when the API sends it', (tester) async {
    await _open(
      tester,
      _order({
        'status': 'cancelled',
        'payment': {'method': 'cash', 'status': 'void'},
        'cancel': {'by': 'cleany', 'reason': 'Out of stock'},
        'times': {
          'placed': '2026-11-15T06:00:00.000Z',
          'cancelled': '2026-11-15T06:30:00.000Z',
        },
      }),
    );
    // Who and why (C144).
    expect(
      find.text('Cancelled by Cleany · \u2068Out of stock\u2069'),
      findsOneWidget,
    );
  });

  testWidgets('C145: packed with a driver chosen: "Driver: <name>", no call', (
    tester,
  ) async {
    await _open(
      tester,
      _order({
        'status': 'packed',
        'driver': {'name': 'Ana Reyes', 'phone': null, 'plate': null},
        'tracking': {'phase': 'packed'},
      }),
    );
    expect(find.text('Driver: Ana Reyes'), findsOneWidget);
    expect(find.textContaining('Call'), findsNothing);
  });

  testWidgets('C146: tracking.late: Running late, no minutes', (tester) async {
    await _open(
      tester,
      _order({
        'driver': {'name': 'Ana Reyes', 'phone': null},
        'tracking': {
          'phase': 'out',
          'late': true,
          'eta': '2099-11-21T13:00:00.000Z',
          'etaMin': 15,
        },
      }),
    );
    expect(find.text('Ana Reyes is on the way'), findsOneWidget);
    expect(find.textContaining('about 15 min'), findsNothing);
    final l = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.text(l.spEtaLate), findsOneWidget);
  });

  testWidgets('C146: late before it leaves: no "sets off" for a passed '
      'window', (tester) async {
    await _open(
      tester,
      _order({
        'status': 'packed',
        'driver': {'name': 'Ana Reyes', 'phone': null},
        'tracking': {'phase': 'packed', 'late': true},
        'times': {
          'placed': '2026-11-15T06:00:00.000Z',
          'accepted': '2026-11-15T06:20:00.000Z',
          'packed': '2026-11-15T07:00:00.000Z',
        },
      }),
    );
    expect(find.textContaining('sets off'), findsNothing);
    expect(find.text('Running late'), findsWidgets);
  });
}
