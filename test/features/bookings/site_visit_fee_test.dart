import 'dart:convert';
import 'dart:io';

import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/features/booking/data/datasources/booking_remote_data_source.dart';
import 'package:cleany/features/booking/data/repositories/api_booking_repository.dart';
import 'package:cleany/features/booking/domain/entities/booking_entities.dart';
import 'package:cleany/features/booking/presentation/widgets/visit_text.dart';
import 'package:cleany/features/bookings/presentation/widgets/booking_api_parts.dart';
import 'package:cleany/features/catalog/data/repositories/api_catalog_repository.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../test_utils/sample_config.dart';

class _Remote extends Mock implements BookingRemoteDataSource {}

/// C160: "Free inspection" only when the API says so (`siteVisitFee: 0`),
/// "Inspection QAR 50" for a fee, nothing extra when it doesn't say.
void main() {
  test('the catalogue and a booking read siteVisitFee', () {
    final live = jsonDecode(
      File('test/fixtures/api/catalog_live_2026-11-11.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final root = live['catalog'] as Map<String, dynamic>;
    (root['booking'] as Map)['policy'] = {'siteVisitFee': 0};
    final catalog = buildCatalog(
      root: root,
      details: [
        for (final d in live['categories'] as List) d as Map<String, dynamic>,
      ],
      companies: const [],
      now: DateTime.utc(2026, 11, 18),
    );
    expect(catalog.policy.siteVisitFee, 0);
    final repo = ApiBookingRepository(
      remote: _Remote(),
      catalog: catalog,
      customerId: () => 'u1',
    );
    addTearDown(repo.dispose);
    Booking detail(Object? fee) => repo.detailForTest({
      'booking': {
        'id': 'b92',
        'ref': 'CLN-40092',
        'status': 'received',
        'pricing': 'quote',
        'category': {'key': 'plumbing'},
        'preferredDate': '2026-11-20',
        'timeWindow': 'morning',
      },
      'policy': {'siteVisitFee': fee},
    });
    expect(detail(0).siteVisitFee, 0);
    expect(detail(null).siteVisitFee, isNull);
  });

  for (final (lang, free, fee) in [
    ('en', 'Free inspection', 'Inspection QAR 50'),
    ('ar', 'معاينة مجانية', 'معاينة'),
  ]) {
    testWidgets('$lang: the words, and the site visit card', (t) async {
      late BuildContext c;
      Future<void> card(num? f) => t.pumpWidget(
        ProviderScope(
          overrides: [sampleConfigOverride],
          child: MaterialApp(
            locale: Locale(lang),
            theme: AppTheme.light(isArabic: lang == 'ar'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  c = context;
                  return SiteVisitCard(
                    visit: SiteVisit(
                      status: 'scheduled',
                      technician: 'Joy Mendoza',
                      start: DateTime.utc(2026, 11, 20, 7),
                    ),
                    status: 'visit_scheduled',
                    fee: f,
                  );
                },
              ),
            ),
          ),
        ),
      );
      await card(0);
      expect(inspectionLabel(c, 0), free);
      expect(inspectionLabel(c, 50), startsWith(fee));
      expect(inspectionLabel(c, null), isNull);
      expect(find.text(free), findsOneWidget);
      // The neutral line stays when the server doesn't say.
      final l = AppLocalizations.of(c);
      expect(quoteFlowText(c, l.bfQuoteFree, null), l.bfQuoteFree);
      expect(quoteFlowText(c, l.bfQuoteFree, 0), l.quoteAfterFreeInspection);
      await card(null);
      expect(find.text(free), findsNothing);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 5));
    });
  }
}
