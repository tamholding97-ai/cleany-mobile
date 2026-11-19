import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/core/widgets/media.dart';
import 'package:cleany/features/catalog/presentation/widgets/category_grid.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/live_api.dart';
import '../../test_utils/sample_config.dart';

/// Owner, 19 Nov: Home's categories are the design's photo tiles again —
/// the API's photo (medium) on the API's focal point, the name in white
/// and who offers it from the API's `providers`.
void main() {
  test('the catalogue keeps the medium photo and counts the providers', () {
    final c = liveCatalog();
    final cat = c.kitCat('residential_cleaning')!;
    expect(cat.look?.tile, endsWith('residential_cleaning-medium.webp'));
    expect(cat.look?.img, endsWith('residential_cleaning-large.webp'));
    expect(cat.partnerCount, isNotNull);
  });

  for (final lang in ['en', 'ar']) {
    testWidgets('$lang: photo tiles at 360 dp, font 1.3, no overflow', (
      t,
    ) async {
      t.view.physicalSize = const Size(360, 1400) * 3;
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      final catalog = liveCatalog();
      final keys = [for (final k in catalog.kitCategories) k.k]
          .take(6)
          .toList();
      await t.pumpWidget(
        ProviderScope(
          overrides: [sampleConfigOverride],
          child: MaterialApp(
            locale: Locale(lang),
            theme: AppTheme.light(isArabic: lang == 'ar'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.3)),
              child: child!,
            ),
            home: Scaffold(
              body: SingleChildScrollView(
                child: CategoryGrid(
                  catalog: catalog,
                  keys: keys,
                  onOpen: (_) {},
                ),
              ),
            ),
          ),
        ),
      );
      await t.pump(const Duration(seconds: 1));
      expect(find.byType(Photo), findsNWidgets(keys.length));
      final l = await AppLocalizations.delegate.load(Locale(lang));
      final n = catalog.kitCat(keys.first)!.partnerCount!;
      expect(find.text(l.catsNCo(n, '')), findsWidgets);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 2));
    });
  }
}
