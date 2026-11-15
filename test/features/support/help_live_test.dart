import 'dart:convert';
import 'dart:io';

import 'package:cleany/app/providers/api_mode_provider.dart';
import 'package:cleany/core/network/api_result.dart';
import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/features/support/data/datasources/help_remote_data_source.dart';
import 'package:cleany/features/support/domain/entities/support_entities.dart';
import 'package:cleany/features/support/domain/repositories/help_repository.dart';
import 'package:cleany/features/support/presentation/pages/help_page.dart';
import 'package:cleany/features/support/presentation/providers/support_providers.dart';
import 'package:cleany/features/support/presentation/widgets/contact_sheet.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/sample_config.dart';

/// The live `/support` (15 Nov: 15 FAQs in 6 categories, phone, WhatsApp,
/// address, hours) shows on Help and Contact Support.
HelpContent _live() => helpFromJson(
  (jsonDecode(
        File('test/fixtures/api/support_live_2026-11-15.json')
            .readAsStringSync(),
      ) as Map)['data']
      as Map,
);

class _Help implements HelpRepository {
  @override
  Future<ApiResult<HelpContent>> help() async => ApiResult.success(_live());

  @override
  Future<ApiResult<void>> sendFeedback({
    required String type,
    required String message,
  }) async => const ApiResult.success(null);
}

Widget _app(Widget home) => ProviderScope(
  overrides: [
    sampleConfigOverride,
    useApiProvider.overrideWithValue(true),
    helpRepositoryProvider.overrideWithValue(_Help()),
  ],
  child: MaterialApp(
    theme: AppTheme.light(isArabic: false),
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  ),
);

void main() {
  testWidgets('Help: the FAQ in its six categories', (t) async {
    t.view.physicalSize = const Size(1200, 6000);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(_app(const HelpPage()));
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    final help = _live();
    expect(help.faqs, hasLength(15));
    // The section labels are shown in capitals.
    for (final c in help.faqCategories) {
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Text &&
              (w.data ?? '').toLowerCase() == c.name.toLowerCase(),
        ),
        findsWidgets,
        reason: c.name,
      );
    }
    expect(find.text(help.faqs.first.question), findsOneWidget);
  });

  testWidgets('Contact: phone, WhatsApp, email, hours and address', (t) async {
    t.view.physicalSize = const Size(1200, 4000);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      _app(
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => showContactSheet(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('open'));
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    final c = _live().contact!;
    expect(find.text(c.phone!), findsWidgets);
    expect(find.text('WhatsApp'), findsOneWidget);
    expect(find.text(c.email), findsOneWidget);
    expect(find.text(c.hours!), findsOneWidget);
    expect(find.text(c.address!), findsOneWidget);
  });
}
