import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/features/booking/domain/entities/booking_entities.dart';
import 'package:cleany/features/booking/domain/services/booking_engine.dart';
import 'package:cleany/features/bookings/presentation/widgets/booking_api_parts.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// The customer is told when the site visit is (guide §5.3), then what
/// the inspection found.
Future<void> _pump(WidgetTester t, Widget child, {String lang = 'en'}) =>
    t.pumpWidget(
      ProviderScope(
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
  test('the site-visit steps are requests still waiting on the company', () {
    for (final s in siteVisitStatuses) {
      expect(requestedStatuses, contains(s));
    }
  });

  testWidgets('a booked visit: its day, time and technician', (t) async {
    await _pump(
      t,
      SiteVisitCard(
        status: 'visit_scheduled',
        visit: SiteVisit(
          status: 'scheduled',
          start: DateTime.utc(2026, 11, 16, 9),
          end: DateTime.utc(2026, 11, 16, 9, 45),
          technician: 'Rahul Nair',
        ),
      ),
    );
    expect(find.text('Site visit'), findsOneWidget);
    expect(find.text('Site visit booked'), findsOneWidget);
    expect(find.text('Technician: Rahul Nair'), findsOneWidget);
    expect(find.textContaining('12:00'), findsOneWidget);
  });

  testWidgets('after the inspection: the issue and the notes, in Arabic', (
    t,
  ) async {
    await _pump(
      t,
      const SiteVisitCard(
        status: 'inspected',
        visit: SiteVisit(
          status: 'done',
          technician: 'Rahul Nair',
          issue: 'Blocked drain line',
          findings: 'The drain tray is cracked.',
        ),
      ),
      lang: 'ar',
    );
    expect(find.text('المعاينة'), findsOneWidget);
    expect(find.text('تمت المعاينة'), findsOneWidget);
    // Typed text as one isolated run (QA B #16).
    expect(find.text('\u2068Blocked drain line\u2069'), findsOneWidget);
  });
}
