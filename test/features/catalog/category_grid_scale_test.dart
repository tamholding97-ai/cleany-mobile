import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/core/widgets/word_safe_text.dart';
import 'package:cleany/features/catalog/presentation/widgets/category_grid.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/live_api.dart';
import '../../test_utils/sample_config.dart';

/// QA: at 360 dp / text 1.3 the names shrank below the "N companies"
/// under them.
void main() {
  testWidgets('a tile\'s subtitle never outgrows its name', (t) async {
    t.view.physicalSize = const Size(720, 1600);
    t.view.devicePixelRatio = 2;
    t.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final catalog = liveCatalog();
    final keys = catalog.kitCategories.map((c) => c.k).take(6).toList();
    await t.pumpWidget(
      ProviderScope(
        overrides: [sampleConfigOverride],
        child: MaterialApp(
          theme: AppTheme.light(isArabic: false),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: CategoryGrid(catalog: catalog, keys: keys, onOpen: (_) {}),
            ),
          ),
        ),
      ),
    );
    await t.pump(const Duration(seconds: 1));
    final names = t
        .widgetList<WordSafeText>(find.byType(WordSafeText))
        .toList();
    expect(names, isNotEmpty);
    final name = t
        .widget<Text>(
          find.descendant(
            of: find.byWidget(names.first),
            matching: find.byType(Text),
          ),
        )
        .style!
        .fontSize!;
    final subs = t
        .widgetList<Text>(find.textContaining('compan'))
        .map((x) => x.style!.fontSize!)
        .toList();
    expect(subs, isNotEmpty);
    for (final s in subs) {
      expect(s, lessThan(name));
    }
  });
}
