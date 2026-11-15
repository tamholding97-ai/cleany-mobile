import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/features/booking/data/datasources/booking_remote_data_source.dart';
import 'package:cleany/features/booking/data/repositories/api_booking_repository.dart';
import 'package:cleany/features/booking/domain/kit/booking_kit.dart';
import 'package:cleany/features/bookings/presentation/widgets/booking_api_parts.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';

import '../../test_utils/live_api.dart';

class _Remote extends Mock implements BookingRemoteDataSource {}

/// The booking's breakdown shows every money line the API sends: the
/// services and the cleaning materials (QA r3/r4: materials left out).
Map<String, dynamic> _detail({
  required String ref,
  required List<(String, num?)> lines,
  required num subtotal,
  required num total,
  String pricing = 'estimate',
}) => {
  'booking': {
    'id': ref,
    'ref': ref,
    'status': 'confirmed',
    'pricing': pricing,
    'category': 'residential_cleaning',
    'workers': 1,
    'hours': 3,
    'money': {
      'subtotal': subtotal,
      'discount': 0,
      'vat': 0,
      'total': total,
      'paymentMethod': 'cash',
      'paymentStatus': 'due',
    },
  },
  'lines': [
    for (final (k, a) in lines)
      {'typeKey': k, 'hours': 2, 'rate': 40, 'amount': a},
  ],
};

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
    useLiveServerKit();
  });
  tearDownAll(BK.useSampleRules);

  Future<void> pump(WidgetTester t, Map<String, dynamic> d) async {
    final repo = ApiBookingRepository(
      remote: _Remote(),
      catalog: liveCatalog(),
      customerId: () => 'u1',
      now: () => DateTime.utc(2026, 11, 15).millisecondsSinceEpoch,
    );
    final b = repo.detailForTest(d);
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(isArabic: false),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(child: MoneyCard(b: b)),
        ),
      ),
    );
  }

  testWidgets('CLN-40012: 111 + 265 + materials 96 = 472', (t) async {
    await pump(
      t,
      _detail(
        ref: 'CLN-40012',
        lines: [('res_regular', 111), ('deep_home', 265)],
        subtotal: 472,
        total: 472,
      ),
    );
    final l = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.text(l.kvSuppliesShort), findsOneWidget);
    expect(find.textContaining('96'), findsWidgets);
    expect(find.textContaining('472'), findsWidgets);
  });

  testWidgets('CLN-40011: 100 + materials 25 = 125', (t) async {
    await pump(
      t,
      _detail(
        ref: 'CLN-40011',
        lines: [('res_regular', 100)],
        subtotal: 125,
        total: 125,
      ),
    );
    final l = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.text(l.kvSuppliesShort), findsOneWidget);
    expect(find.textContaining('25'), findsWidgets);
  });

  testWidgets('CLN-40010 (quotation): no materials made up from the '
      'subtotal when the lines have no amount', (t) async {
    await pump(
      t,
      _detail(
        ref: 'CLN-40010',
        pricing: 'quote',
        lines: [('pl_leak', null)],
        subtotal: 130,
        total: 130,
      ),
    );
    final l = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.text(l.kvSuppliesShort), findsNothing);
    expect(find.textContaining('130'), findsWidgets);
  });
}
