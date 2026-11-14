import 'package:cleany/app/providers/app_providers.dart';
import 'package:cleany/app/providers/auth_session_provider.dart';
import 'package:cleany/app/providers/boot_provider.dart';
import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/core/widgets/media.dart';
import 'package:cleany/features/auth/domain/entities/user_entity.dart';
import 'package:cleany/features/auth/presentation/viewmodels/current_user_viewmodel.dart';
import 'package:cleany/features/catalog/data/repositories/sample_catalog_repository.dart';
import 'package:cleany/features/catalog/presentation/pages/companies_page.dart';
import 'package:cleany/features/catalog/presentation/pages/categories_page.dart';
import 'package:cleany/features/catalog/presentation/pages/search_page.dart';
import 'package:cleany/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:cleany/features/home/presentation/pages/home_page.dart';
import 'package:cleany/features/shop/data/repositories/sample_shop_repository.dart';
import 'package:cleany/features/shop/presentation/pages/shop_category_page.dart';
import 'package:cleany/features/shop/presentation/providers/shop_providers.dart';
import 'package:cleany/features/shop/presentation/providers/shop_search_provider.dart';
import 'package:cleany/features/shop/presentation/widgets/shop_parts.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../test_utils/hive_test_utils.dart';
import '../test_utils/sample_config.dart';

/// Screens that wait on a repository show a skeleton shaped like their
/// content, then the content.

class _Done extends BootController {
  @override
  BootPhase build() => BootPhase.done;
}

/// Signed out: the session isn't read from the device's secure storage,
/// which has no plugin in a widget test (the Shop waits on it).
class _SignedOut extends AuthSessionController {
  @override
  Future<bool> build() async => false;
}

class _Guest extends CurrentUserViewModel {
  @override
  Future<UserEntity?> build() async => null;
}

/// The app's real fonts: the test font is much larger and would overflow
/// layouts that fit on a phone.
Future<void> _loadFonts() async {
  for (final (family, file) in const [
    ('Bricolage Grotesque', 'BricolageGrotesque-Variable.ttf'),
    ('Instrument Sans', 'InstrumentSans-Variable.ttf'),
    ('Phosphor', 'Phosphor.ttf'),
    ('PhosphorLight', 'Phosphor-Light.ttf'),
    ('PhosphorFill', 'Phosphor-Fill.ttf'),
  ]) {
    final loader = FontLoader(family)
      ..addFont(rootBundle.load('assets/fonts/$file'));
    await loader.load();
  }
}

Future<void> _open(
  WidgetTester t,
  Widget page, {
  List<dynamic> overrides = const [],
}) async {
  await t.runAsync(_loadFonts);
  t.view.physicalSize = const Size(780, 1688);
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  final router = GoRouter(
    initialLocation: '/',
    routes: [GoRoute(path: '/', builder: (context, s) => page)],
  );
  addTearDown(router.dispose);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        sampleConfigOverride,
        hiveServiceProvider.overrideWithValue(MemoryHiveService()),
        bootProvider.overrideWith(_Done.new),
        currentUserProvider.overrideWith(_Guest.new),
        authSessionProvider.overrideWith(_SignedOut.new),
        shopSearchProvider.overrideWith((ref, q) async => const []),
        catalogRepositoryProvider.overrideWith(
          (ref) => SampleCatalogRepository(
            rawConfig: const {
              'next_available': {'enabled': false},
              'shop': {'enabled': true},
            },
          ),
        ),
        ...overrides.cast(),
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
}

Future<void> _finish(WidgetTester t) async {
  await t.pumpWidget(const SizedBox.shrink());
  await t.pump(const Duration(seconds: 6));
}

void main() {
  testWidgets('Companies: a skeleton, then the companies', (t) async {
    await _open(t, const CompaniesPage());
    await t.pump();
    expect(find.byType(Skeleton), findsWidgets);
    // The title is known before the catalogue.
    expect(find.text('Partner companies'), findsWidgets);
    expect(find.text('Lumen Home Care'), findsNothing);

    await t.pump(const Duration(seconds: 2));
    expect(find.byType(Skeleton), findsNothing);
    expect(find.text('Lumen Home Care'), findsOneWidget);
    await _finish(t);
  });

  testWidgets('Cleany Services: a skeleton, then the categories', (t) async {
    await _open(t, const CategoriesPage());
    await t.pump();
    expect(find.byType(Skeleton), findsWidgets);
    expect(find.text('Book'), findsNothing);

    await t.pump(const Duration(seconds: 2));
    expect(find.byType(Skeleton), findsNothing);
    expect(find.text('Book'), findsWidgets);
    await _finish(t);
  });

  testWidgets('Home: the catalogue sections shimmer while they load', (
    t,
  ) async {
    await _open(t, const HomePage());
    await t.pump();
    expect(find.byType(Skeleton), findsWidgets);

    for (var i = 0; i < 80; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(Skeleton), findsNothing);
    await _finish(t);
  });

  testWidgets('Search: the browse section shimmers, then the categories', (
    t,
  ) async {
    await _open(t, const SearchPage());
    await t.pump();
    expect(find.byType(Skeleton), findsWidgets);

    await t.pump(const Duration(seconds: 2));
    expect(find.byType(Skeleton), findsNothing);
    expect(find.text('Residential Cleaning'), findsWidgets);
    await _finish(t);
  });

  testWidgets('Shop category: product skeletons, then the products', (t) async {
    final repo = SampleShopRepository(
      delay: (a, b) => Future<void>.delayed(const Duration(milliseconds: 400)),
    );
    await _open(
      t,
      const ShopCategoryPage(categoryKey: 'best'),
      overrides: [shopRepositoryProvider.overrideWith((ref) => repo)],
    );
    await t.pump();
    expect(find.byType(Skeleton), findsWidgets);
    expect(find.byType(ProductCard), findsNothing);

    for (var i = 0; i < 80; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(Skeleton), findsNothing);
    expect(find.byType(ProductCard), findsWidgets);
    await _finish(t);
  });
}
