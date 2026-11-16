import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/features/booking/domain/kit/booking_kit.dart';
import 'package:cleany/features/booking/presentation/widgets/booking_sheets.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/live_api.dart';
import '../../test_utils/sample_config.dart';

/// QA B #19: no "free inspection" claim the API doesn't make.
void main() {
  tearDown(BK.useSampleRules);

  testWidgets('plumbing, API mode: no "A free inspection" row', (t) async {
    t.view.physicalSize = const Size(1600, 4000);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    useLiveServerKit(latest: true);
    final catalog = liveCatalog();
    await t.pumpWidget(
      ProviderScope(
        overrides: [sampleConfigOverride],
        child: MaterialApp(
          locale: const Locale('en'),
          theme: AppTheme.light(isArabic: false),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: GoodToKnowSheet(
                catalog: catalog,
                category: 'plumbing',
                types: const ['pl_leak'],
                providerId: 'cleany',
                close: () {},
                onContinue: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await t.pump();
    expect(find.textContaining('free inspection'), findsNothing);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 5));
  });
}
