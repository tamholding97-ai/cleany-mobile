import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/core/utils/i18n.dart';
import 'package:cleany/features/catalog/data/repositories/sample_catalog_repository.dart';
import 'package:cleany/features/home/domain/entities/upcoming_visit.dart';
import 'package:cleany/features/home/presentation/widgets/upcoming_card.dart';
import 'package:cleany/features/home/presentation/widgets/upcoming_deck.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

UpcomingVisit _visit(int i, {num? hours = 3}) {
  final start = DateTime.utc(2026, 11, 21 + i, 6);
  return UpcomingVisit(
    id: 'b$i',
    status: 'confirmed',
    name: Bilingual('Deep clean $i', 'تنظيف عميق $i'),
    start: start,
    end: start.add(const Duration(hours: 3)),
    hours: hours,
  );
}

void main() {
  final catalog = buildSampleCatalog();

  for (final lang in ['en', 'ar']) {
    testWidgets('$lang: a 2.5-hour visit reads 2.5 hours, not 3', (t) async {
      await t.pumpWidget(
        MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: UpcomingCard(
              visit: _visit(0, hours: 2.5),
              catalog: catalog,
              onOpen: () {},
            ),
          ),
        ),
      );
      await t.pump(const Duration(seconds: 1));
      expect(
        find.textContaining(lang == 'ar' ? '2.5 ساعة' : '2.5 hours'),
        findsOneWidget,
      );
      expect(find.textContaining('3 hours'), findsNothing);
    });
  }

  testWidgets('a quotation with no length from the API shows none', (t) async {
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: UpcomingCard(
            visit: _visit(0, hours: null),
            catalog: catalog,
            onOpen: () {},
          ),
        ),
      ),
    );
    await t.pump(const Duration(seconds: 1));
    expect(find.textContaining('hour'), findsNothing);
  });

  Future<AppLocalizations> pump(
    WidgetTester t,
    int n, {
    String lang = 'en',
    List<String>? opened,
    bool still = false,
  }) async {
    t.view.physicalSize = const Size(360, 900) * 3;
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        locale: Locale(lang),
        theme: AppTheme.light(isArabic: lang == 'ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.3),
            disableAnimations: still,
          ),
          child: child!,
        ),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: UpcomingDeck(
              visits: [for (var i = 0; i < n; i++) _visit(i)],
              catalog: catalog,
              onOpen: (v) => opened?.add(v.id),
              onSeeAll: () => opened?.add('all'),
            ),
          ),
        ),
      ),
    );
    await t.pump(const Duration(seconds: 1));
    return AppLocalizations.delegate.load(Locale(lang));
  }

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 300));
    }
  }

  int active(WidgetTester t) {
    for (var i = 0; i < 5; i++) {
      final f = find.byKey(ValueKey('deck-dot-$i'));
      if (f.evaluate().isEmpty) break;
      if (t.getSize(f).width > 16) return i;
    }
    return -1;
  }

  testWidgets('one visit: the single card, no deck or dots', (t) async {
    final l = await pump(t, 1);
    expect(find.byType(UpcomingCard), findsOneWidget);
    expect(find.byKey(const ValueKey('deck-dot-0')), findsNothing);
    expect(find.text(l.visitNofM(1, 1)), findsNothing);
    expect(t.takeException(), isNull);
    await t.pump(const Duration(seconds: 2));
  });

  for (final lang in ['en', 'ar']) {
    testWidgets('$lang: three visits stack; a swipe advances, dots follow', (
      t,
    ) async {
      final l = await pump(t, 3, lang: lang);
      expect(find.byType(UpcomingCard), findsNWidgets(3));
      expect(find.text(l.visitNofM(1, 3)), findsWidgets);
      expect(active(t), 0);
      // The deck: the front card + the peek.
      final front = t.getSize(find.byKey(const ValueKey('deck-b0')));
      final stack = t.getSize(
        find
            .ancestor(
              of: find.byKey(const ValueKey('deck-b0')),
              matching: find.byType(Stack),
            )
            .first,
      );
      expect(stack.height, front.height + UpcomingDeck.peek);
      // Forward is left in English, right in Arabic (mirrored).
      final dx = lang == 'ar' ? 250.0 : -250.0;
      await t.drag(find.byKey(const ValueKey('deck-b0')), Offset(dx, 0));
      await settle(t);
      expect(active(t), 1);
      // A short drag springs back.
      await t.drag(find.byKey(const ValueKey('deck-b1')), Offset(dx / 8, 0));
      await settle(t);
      expect(active(t), 1);
      await t.drag(find.byKey(const ValueKey('deck-b1')), Offset(dx, 0));
      await settle(t);
      expect(active(t), 2);
      // Loops back to the first.
      await t.drag(find.byKey(const ValueKey('deck-b2')), Offset(dx, 0));
      await settle(t);
      expect(active(t), 0);
      expect(t.takeException(), isNull);
      await t.pump(const Duration(seconds: 2));
    });
  }

  testWidgets('animations off (system setting): a swipe still advances', (
    t,
  ) async {
    await pump(t, 3, still: true);
    expect(active(t), 0);
    await t.drag(find.byKey(const ValueKey('deck-b0')), const Offset(-250, 0));
    await settle(t);
    expect(active(t), 1);
    expect(find.byKey(const ValueKey('deck-b1')), findsWidgets);
    expect(t.takeException(), isNull);
    await t.pump(const Duration(seconds: 2));
  });

  testWidgets('tap opens the front visit; See all goes to Bookings', (t) async {
    final opened = <String>[];
    final l = await pump(t, 3, opened: opened);
    await t.tap(find.byKey(const ValueKey('deck-b0')));
    await t.tap(find.text(l.seeAll));
    await t.pump(const Duration(seconds: 2));
    expect(opened, ['b0', 'all']);
  });
}
