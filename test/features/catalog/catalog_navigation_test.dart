import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:cleany/app/providers/api_mode_provider.dart';
import 'package:cleany/app/providers/app_providers.dart';
import 'package:cleany/app/providers/boot_provider.dart';
import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/features/auth/domain/entities/user_entity.dart';
import 'package:cleany/features/auth/presentation/viewmodels/current_user_viewmodel.dart';
import 'package:cleany/features/catalog/data/repositories/sample_catalog_repository.dart';
import 'package:cleany/features/catalog/presentation/pages/categories_page.dart';
import 'package:cleany/features/catalog/presentation/pages/companies_page.dart';
import 'package:cleany/features/catalog/presentation/pages/kit_category_page.dart';
import 'package:cleany/features/catalog/presentation/pages/search_page.dart';
import 'package:cleany/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:cleany/features/home/presentation/pages/home_page.dart';
import 'package:cleany/features/shop/presentation/providers/shop_search_provider.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../test_utils/hive_test_utils.dart';
import '../../test_utils/sample_config.dart';

Future<void> _loadFonts() async {
  for (final (family, file) in const [
    ('Bricolage Grotesque', 'BricolageGrotesque-Variable.ttf'),
    ('Instrument Sans', 'InstrumentSans-Variable.ttf'),
    ('Phosphor', 'Phosphor.ttf'),
    ('PhosphorFill', 'Phosphor-Fill.ttf'),
  ]) {
    final loader = FontLoader(family)
      ..addFont(rootBundle.load('assets/fonts/$file'));
    await loader.load();
  }
}

class _Done extends BootController {
  @override
  BootPhase build() => BootPhase.done;
}

class _Guest extends CurrentUserViewModel {
  @override
  Future<UserEntity?> build() async => null;
}

Future<List<Uri>> _open(
  WidgetTester t,
  String start,
  Map<String, Widget> pages, {
  List<Override> extra = const [],
}) async {
  t.view.physicalSize = const Size(780, 1688);
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.runAsync(_loadFonts);
  final seen = <Uri>[];
  final router = GoRouter(
    initialLocation: start,
    routes: [
      for (final e in pages.entries)
        GoRoute(path: e.key, builder: (context, s) => e.value),
    ],
    errorBuilder: (context, s) {
      seen.add(s.uri);
      return const Scaffold(body: Text('stub'));
    },
  );
  addTearDown(router.dispose);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        sampleConfigOverride,
        hiveServiceProvider.overrideWithValue(MemoryHiveService()),
        bootProvider.overrideWith(_Done.new),
        currentUserProvider.overrideWith(_Guest.new),
        shopSearchProvider.overrideWith((ref, q) async => const []),
        ...extra,
        catalogRepositoryProvider.overrideWith(
          (ref) => SampleCatalogRepository(
            rawConfig: const {
              'next_available': {'enabled': false},
              'shop': {'enabled': true},
            },
          ),
        ),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('en'),
        theme: AppTheme.light(isArabic: false),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await t.pump(const Duration(seconds: 2));
  // `pushTo` ignores taps for 450ms after a push, on the real clock.
  await t.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 500)),
  );
  return seen;
}

Future<void> _finish(WidgetTester t) async {
  await t.pumpWidget(const SizedBox.shrink());
  await t.pump(const Duration(seconds: 6));
}

void main() {
  testWidgets('Home search opens the Search tab', (t) async {
    final seen = await _open(t, '/home', {'/home': const HomePage()});
    await t.tap(find.text('Search for a service or product'));
    await t.pump(const Duration(seconds: 1));
    expect(seen.last.path, '/search');
    await _finish(t);
  });

  testWidgets('API mode, no popular searches (offline): no empty heading', (
    t,
  ) async {
    await _open(
      t,
      '/search',
      {'/search': const SearchPage()},
      extra: [
        useApiProvider.overrideWithValue(true),
        searchHomeProvider.overrideWith((ref) async => null),
      ],
    );
    expect(find.text('Popular searches'), findsNothing);
    expect(find.text('Residential Cleaning'), findsWidgets);
    await _finish(t);
  });

  testWidgets('a Search category tile opens its page', (t) async {
    final seen = await _open(t, '/search', {'/search': const SearchPage()});
    await t.tap(find.text('Residential Cleaning').first);
    await t.pump(const Duration(seconds: 1));
    expect(seen.last.path, '/kit-categories/residential_cleaning');
    await _finish(t);
  });

  testWidgets('a company row opens the company', (t) async {
    final seen = await _open(t, '/companies', {
      '/companies': const CompaniesPage(),
    });
    await t.tap(find.text('Lumen Home Care'));
    await t.pump(const Duration(seconds: 1));
    expect(seen.last.path, '/companies/lumen');
    await _finish(t);
  });

  testWidgets('Book passes the category to the booking form', (t) async {
    final seen = await _open(t, '/categories', {
      '/categories': const CategoriesPage(),
    });
    await t.tap(find.text('Book').first);
    await t.pump(const Duration(seconds: 1));
    expect(seen.last.path, '/book/customer');
    expect(seen.last.queryParameters['category'], 'residential_cleaning');
    expect(seen.last.queryParameters['intro'], '1');
    await _finish(t);
  });

  testWidgets('a Cleany service type pre-selects provider and type', (t) async {
    final seen = await _open(t, '/kit-categories/deep_cleaning', {
      '/kit-categories/deep_cleaning': const KitCategoryPage(
        categoryKey: 'deep_cleaning',
      ),
    });
    await t.tap(find.text('Kitchen deep cleaning'));
    await t.pump(const Duration(seconds: 1));
    expect(seen.last.path, '/book/customer');
    expect(seen.last.queryParameters['provider'], 'cleany');
    expect(seen.last.queryParameters['types'], 'deep_kitchen');
    await _finish(t);
  });
}
