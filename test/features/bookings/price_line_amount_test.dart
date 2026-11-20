import 'package:cleany/features/booking/domain/entities/booking_entities.dart';
import 'package:cleany/features/booking/presentation/widgets/visit_text.dart';
import 'package:cleany/features/catalog/data/repositories/sample_catalog_repository.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a quotation line the API sent without an amount shows none, '
      'not QAR 0.00', (t) async {
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PriceLines(
            catalog: buildSampleCatalog(),
            price: const BookingPrice(
              providerId: 'cleany',
              kind: 'quote',
              lines: [
                PriceLine(kitType: 'pl_drain', subtotal: 0, amountSent: false),
              ],
              hours: 2,
              cleaners: 1,
              supplies: 0,
              subtotal: 200,
              total: 200,
            ),
          ),
        ),
      ),
    );
    await t.pump();
    expect(find.textContaining('0.00'), findsNothing);
    expect(t.takeException(), isNull);
  });
}
