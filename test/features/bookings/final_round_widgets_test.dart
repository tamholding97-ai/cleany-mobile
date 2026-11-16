import 'dart:convert';
import 'dart:io';

import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/features/booking/data/datasources/booking_remote_data_source.dart';
import 'package:cleany/features/booking/data/repositories/api_booking_repository.dart';
import 'package:cleany/features/booking/domain/entities/booking_entities.dart';
import 'package:cleany/features/booking/presentation/providers/booking_providers.dart';
import 'package:cleany/features/bookings/presentation/widgets/booking_api_parts.dart';
import 'package:cleany/features/bookings/presentation/widgets/booking_parts.dart';
import 'package:cleany/features/catalog/data/repositories/api_catalog_repository.dart';
import 'package:cleany/features/catalog/domain/entities/catalog.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../test_utils/sample_config.dart';

class _Remote extends Mock implements BookingRemoteDataSource {}

Catalog _catalog() {
  final live = jsonDecode(
    File('test/fixtures/api/catalog_live_2026-11-11.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  return buildCatalog(
    root: live['catalog'] as Map<String, dynamic>,
    details: [
      for (final d in live['categories'] as List) d as Map<String, dynamic>,
    ],
    companies: const [],
    now: DateTime.utc(2026, 11, 11),
  );
}

Future<void> _pump(WidgetTester t, Widget child, {String lang = 'en'}) =>
    t.pumpWidget(
      ProviderScope(
        overrides: [sampleConfigOverride],
        child: MaterialApp(
          locale: Locale(lang),
          theme: AppTheme.light(isArabic: lang == 'ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    );

void main() {
  testWidgets('the site visit names the technician in Arabic', (t) async {
    await _pump(
      t,
      const SiteVisitCard(
        status: 'visit_scheduled',
        visit: SiteVisit(
          status: 'scheduled',
          technician: 'Rahul Nair',
          technicianAr: 'راهول ناير',
        ),
      ),
      lang: 'ar',
    );
    expect(find.textContaining('راهول ناير'), findsOneWidget);
    expect(find.textContaining('Rahul Nair'), findsNothing);
  });

  testWidgets('QA A5: a quotation accepted: the company confirms the time, not '
      '"Accept the quotation"', (t) async {
    final catalog = _catalog();
    final repo = ApiBookingRepository(
      remote: _Remote(),
      catalog: catalog,
      customerId: () => 'u1',
    );
    addTearDown(repo.dispose);
    // Live CLN-40033 right after accepting (15 Nov).
    final b = repo.detailForTest({
      'booking': {
        'id': 'b33',
        'ref': 'CLN-40033',
        'status': 'quote_accepted',
        'pricing': 'quote',
        'source': 'website',
        'category': {'key': 'ac_services'},
        'preferredDate': '2026-11-18',
        'timeWindow': 'morning',
      },
      'quotes': {
        'final': {
          'amount': 210,
          'total': 210,
          'status': 'accepted',
          'validUntil': '2026-11-18T14:37:59.942Z',
        },
      },
      'events': [
        {'status': 'received', 'createdAt': '2026-11-14T12:12:22.528Z'},
        {'status': 'quote_sent', 'createdAt': '2026-11-15T14:37:59.942Z'},
        {'status': 'quote_accepted', 'createdAt': '2026-11-15T14:39:34.288Z'},
      ],
    });
    await _pump(t, BookingTimeline(b: b, data: BookingData(repo, catalog, 0)));
    final l = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.textContaining(l.tlNowAccept), findsNothing);
    expect(find.textContaining('arrival time'), findsOneWidget);
  });

  testWidgets('QA B #8, C150: a cancelled booking shows the customer\'s reason '
      'next to the company\'s note', (t) async {
    final catalog = _catalog();
    final repo = ApiBookingRepository(
      remote: _Remote(),
      catalog: catalog,
      customerId: () => 'u1',
    );
    addTearDown(repo.dispose);
    // As live CLN-40037 (15 Nov).
    final b = repo.detailForTest({
      'booking': {
        'id': 'b37',
        'ref': 'CLN-40037',
        'status': 'cancelled',
        'pricing': 'estimate',
        'source': 'app',
        'category': {'key': 'residential_cleaning'},
        'preferredDate': '2026-11-18',
        'timeWindow': 'morning',
        // C150: the customer's reason; the company's words separately.
        'cancelReason': 'mistake',
      },
      'cancellation': {
        'status': 'accepted',
        'reason': 'mistake',
        'note': '',
        'companyNote': 'Cancelled as you asked.',
        'requestedAt': '2026-11-15T20:00:00Z',
      },
      'events': [
        {'status': 'received', 'createdAt': '2026-11-15T19:00:00Z'},
        {'status': 'cancelled', 'createdAt': '2026-11-15T20:10:00Z'},
      ],
    });
    await _pump(t, BookingTimeline(b: b, data: BookingData(repo, catalog, 0)));
    expect(
      find.textContaining(RegExp(r'Your reason: \S?I booked by mistake')),
      findsOne,
    );
    expect(
      find.textContaining(RegExp(r"note: \S?Cancelled as you asked\.")),
      findsOne,
    );
    // Not the key itself, not twice.
    expect(find.textContaining('Reason: '), findsNothing);
  });

  testWidgets('QA B #15: confirmed with a time: "Arrives …", not "choosing '
      'the exact arrival time"', (t) async {
    final catalog = _catalog();
    final repo = ApiBookingRepository(
      remote: _Remote(),
      catalog: catalog,
      customerId: () => 'u1',
    );
    addTearDown(repo.dispose);
    // As live CLN-40031 (Sidra, confirmed).
    final b = repo.detailForTest({
      'booking': {
        'id': 'b31',
        'ref': 'CLN-40031',
        'status': 'confirmed',
        'pricing': 'estimate',
        'source': 'app',
        'category': {'key': 'residential_cleaning'},
        'preferredDate': '2026-11-17',
        'timeWindow': 'afternoon',
        'startAt': '2026-11-17T10:00:00.000Z',
        'endAt': '2026-11-17T13:00:00.000Z',
      },
      'events': [
        {'status': 'received', 'createdAt': '2026-11-15T19:00:00Z'},
        {'status': 'confirmed', 'createdAt': '2026-11-15T20:10:00Z'},
      ],
    });
    await _pump(t, BookingTimeline(b: b, data: BookingData(repo, catalog, 0)));
    expect(
      find.textContaining('choosing the exact arrival time'),
      findsNothing,
    );
    expect(find.textContaining('Arrives '), findsOneWidget);
  });

  testWidgets('final QA #3: a site visit still ahead is the current step, '
      'not "Inspection done"', (t) async {
    final catalog = _catalog();
    final repo = ApiBookingRepository(
      remote: _Remote(),
      catalog: catalog,
      customerId: () => 'u1',
    );
    addTearDown(repo.dispose);
    // As live CLN-40029 (Sidra, visit_scheduled, visit Tue 17 Nov 10:00).
    final b = repo.detailForTest({
      'booking': {
        'id': 'b29',
        'ref': 'CLN-40029',
        'status': 'visit_scheduled',
        'pricing': 'quote',
        'source': 'app',
        'category': {'key': 'plumbing'},
        'preferredDate': '2026-11-17',
        'timeWindow': 'morning',
      },
      'siteVisit': {
        'status': 'scheduled',
        'start': '2026-11-17T07:00:00.000Z',
        'end': '2026-11-17T07:45:00.000Z',
        'technician': 'Joy Mendoza',
        'issue': 'Kitchen sink drains slowly',
      },
      'events': [
        {'status': 'received', 'createdAt': '2026-11-15T19:00:00Z'},
        {'status': 'visit_scheduled', 'createdAt': '2026-11-15T20:10:00Z'},
      ],
    });
    await _pump(t, BookingTimeline(b: b, data: BookingData(repo, catalog, 0)));
    final l = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.text(l.tlInspected), findsNothing);
    expect(find.text(l.tlInspection), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Text &&
            (w.data ?? '').startsWith(l.siteVisitT) &&
            (w.data ?? '').contains('Joy'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('QA A9: Reschedule off says why, as the server does', (t) async {
    final l = await AppLocalizations.delegate.load(const Locale('en'));
    for (final (reason, text) in [
      ('cancel_pending', l.reschedCancelPending('Sidra')),
      ('closed', l.reschedClosed),
      ('late', l.reschedLate(24)),
    ]) {
      await _pump(
        t,
        RescheduleNote(
          rule: RescheduleRule(allowed: false, reason: reason, minHours: 24),
          company: 'Sidra',
        ),
      );
      expect(find.text(text), findsOneWidget);
    }
    await _pump(
      t,
      const RescheduleNote(
        rule: RescheduleRule(allowed: false, reason: 'loading'),
        company: 'Sidra',
      ),
    );
    expect(find.byType(Text), findsNothing);
  });

  // Last check: CLN-40033's quotation showed no VAT with `vat: 0`, while
  // the booking and the receipt said "VAT (0%)".
  testWidgets('a quotation with vat 0 shows its VAT line', (t) async {
    await _pump(
      t,
      const QuoteDetailLines(detail: QuoteDetail(labour: 150, vat: 0)),
    );
    expect(find.textContaining('VAT'), findsOneWidget);
  });
}
