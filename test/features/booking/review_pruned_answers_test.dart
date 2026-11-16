import 'package:cleany/features/booking/domain/kit/booking_kit.dart';
import 'package:cleany/features/booking/presentation/widgets/visit_text.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/live_api.dart';

/// Final QA #1: Office (size 150) → Apartment: the review no longer lists
/// the size, as the request doesn't send it.
void main() {
  tearDown(BK.useSampleRules);

  for (final lang in ['en', 'ar']) {
    testWidgets('$lang: an answer that stopped applying isn\'t listed', (
      t,
    ) async {
      useLiveServerKit(latest: true);
      final p = BK.blank()
        ..['service'] = {
          'category': 'residential_cleaning',
          'types': ['res_move'],
        };
      BK.set(p, 'property_type', 'office');
      BK.set(p, 'size', 150);
      BK.set(p, 'property_type', 'apartment');
      BK.set(p, 'rooms', 2);
      BK.set(p, 'bathrooms', 2);
      BK.set(p, 'materials', 'cleany');
      late Map<String, List<AnswerRow>> rows;
      await t.pumpWidget(
        MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              rows = answerRows(context, p, const [], 'Najma');
              return const SizedBox();
            },
          ),
        ),
      );
      final values = [
        for (final r in rows.values.expand((x) => x)) '${r.k} ${r.v}',
      ];
      expect(
        values.where((v) => v.contains('150')),
        isEmpty,
        reason: '$values',
      );
    });
  }
}
