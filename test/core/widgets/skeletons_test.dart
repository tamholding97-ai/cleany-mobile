import 'package:cleany/core/widgets/media.dart';
import 'package:cleany/core/widgets/skeletons.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child, {bool still = false}) => MaterialApp(
  locale: const Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, page) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: still),
    child: page!,
  ),
  home: Scaffold(
    body: SingleChildScrollView(
      child: SizedBox(width: 390, child: child),
    ),
  ),
);

Future<void> _done(WidgetTester t) async {
  await t.pumpWidget(const SizedBox.shrink());
}

void main() {
  final blocks = <String, Widget>{
    'SkeletonLines': const SkeletonLines(lines: 3),
    'SkeletonTitle': const SkeletonTitle(),
    'SkeletonSecHead': const SkeletonSecHead(),
    'SkeletonRow': const SkeletonRow(trail: true),
    'SkeletonGroup': const SkeletonGroup(rows: 3),
    'SkeletonCard': const SkeletonCard(),
    'SkeletonList': const SkeletonList(count: 3),
    'SkeletonTile': const SizedBox(width: 110, child: SkeletonTile()),
    'SkeletonGrid': const SkeletonGrid(count: 5),
    'SkeletonProductCard': const SizedBox(
      width: 170,
      child: SkeletonProductCard(),
    ),
    'SkeletonChips': const SkeletonChips(),
    'SkeletonInput': const SkeletonInput(),
    'SkeletonSeg': const SkeletonSeg(),
  };

  for (final e in blocks.entries) {
    testWidgets('${e.key} lays out and shimmers', (t) async {
      await t.pumpWidget(_app(e.value));
      await t.pump(const Duration(milliseconds: 100));
      expect(t.takeException(), isNull);
      expect(find.byType(Skeleton), findsWidgets);
      expect(t.hasRunningAnimations, isTrue);
      await _done(t);
    });
  }

  testWidgets('a grid fills its rows to the count', (t) async {
    await t.pumpWidget(_app(const SkeletonGrid(count: 5, columns: 2)));
    expect(find.byType(SkeletonTile), findsNWidgets(5));
    await _done(t);
  });

  testWidgets('a group has one row per row asked for', (t) async {
    await t.pumpWidget(_app(const SkeletonGroup(rows: 4)));
    expect(find.byType(SkeletonRow), findsNWidgets(4));
    await _done(t);
  });

  testWidgets('with reduced motion a skeleton stays still', (t) async {
    await t.pumpWidget(_app(const SkeletonList(count: 2), still: true));
    expect(find.byType(Skeleton), findsWidgets);
    expect(t.hasRunningAnimations, isFalse);
    // Nothing to wait for: it settles at once.
    await t.pumpAndSettle();
    await _done(t);
  });

  testWidgets('a skeleton area says it is loading', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(_app(const SkeletonArea(child: SkeletonCard())));
    expect(find.bySemanticsLabel('Loading…'), findsOneWidget);
    handle.dispose();
    await _done(t);
  });

  testWidgets('PageSkeleton keeps the nav bar and a known title', (t) async {
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const PageSkeleton(title: 'Companies'),
      ),
    );
    expect(find.text('Companies'), findsWidgets);
    expect(find.byType(SkeletonGroup), findsOneWidget);
    await _done(t);
  });

  testWidgets('PageSkeleton with a hero opens on the picture', (t) async {
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const PageSkeleton(hero: 300),
      ),
    );
    final hero = t.getSize(find.byType(Skeleton).first);
    expect(hero.height, 300);
    await _done(t);
  });
}
