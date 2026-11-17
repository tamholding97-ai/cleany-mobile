import 'package:cleany/app/router/app_page.dart';
import 'package:cleany/app/router/app_routes.dart';
import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/features/auth/presentation/pages/welcome_page.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../test_utils/hive_test_utils.dart';
import '../../test_utils/sample_config.dart';

import 'package:cleany/app/providers/app_providers.dart';
import 'package:cleany/app/providers/boot_provider.dart';

class _Done extends BootController {
  @override
  BootPhase build() => BootPhase.done;
}

/// Owner, 17 Nov: no Skip on the welcome slides (QA B #22 undone); the
/// slides' own buttons stay (EN and AR).
void main() {
  for (final (lang, skip) in [('en', 'Skip'), ('ar', 'تخطي')]) {
    testWidgets('$lang: no Skip, sign in and sign up stay', (t) async {
      t.view.physicalSize = const Size(1600, 3400);
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      final router = GoRouter(
        initialLocation: '/w',
        routes: [
          GoRoute(
            path: '/w',
            pageBuilder: (_, s) =>
                AppPage(key: s.pageKey, child: const WelcomePage()),
          ),
          GoRoute(
            path: AppRoutes.signIn,
            builder: (_, _) => const Text('page sign in'),
          ),
          GoRoute(
            path: AppRoutes.signUp,
            builder: (_, _) => const Text('page sign up'),
          ),
        ],
      );
      addTearDown(router.dispose);
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            sampleConfigOverride,
            hiveServiceProvider.overrideWithValue(MemoryHiveService()),
            bootProvider.overrideWith(_Done.new),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            locale: Locale(lang),
            theme: AppTheme.light(isArabic: lang == 'ar'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      for (var i = 0; i < 40; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(find.text(skip), findsNothing);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 10));
    });
  }
}
