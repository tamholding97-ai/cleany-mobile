import 'package:cleany/app/providers/app_providers.dart';
import 'package:cleany/app/providers/auth_session_provider.dart';
import 'package:cleany/app/providers/boot_provider.dart';
import 'package:cleany/core/network/api_result.dart';
import 'package:cleany/core/network/paged.dart';
import 'package:cleany/core/services/toast_service.dart';
import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/features/profile/domain/entities/account_entities.dart';
import 'package:cleany/features/profile/presentation/providers/account_providers.dart';
import 'package:cleany/features/support/domain/entities/support_entities.dart';
import 'package:cleany/features/support/domain/repositories/support_repository.dart';
import 'package:cleany/features/support/presentation/pages/tickets_page.dart';
import 'package:cleany/features/support/presentation/providers/support_providers.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../test_utils/hive_test_utils.dart';
import '../../test_utils/sample_config.dart';

class _Done extends BootController {
  @override
  BootPhase build() => BootPhase.done;
}

class _Member extends AuthSessionController {
  @override
  Future<bool> build() async => true;
}

class _MockRepo extends Mock implements SupportRepository {}

class _MockToast extends Mock implements ToastService {}

Ticket _t(int i) => Ticket(
  id: 't$i',
  ref: 'SR-${1000 + i}',
  type: 'other',
  description: 'Request number $i',
  status: 'open',
  createdAt: DateTime.utc(2026, 11, 1).subtract(Duration(hours: i)),
  history: const [],
);

void main() {
  testWidgets('scrolling to the end of My requests asks for page 2, once', (
    t,
  ) async {
    final repo = _MockRepo();
    when(() => repo.reviewed).thenAnswer((_) => const Stream.empty());
    when(() => repo.page(page: 1, pageSize: any(named: 'pageSize'))).thenAnswer(
      (_) async => ApiResult.success(
        Paged(
          items: [for (var i = 0; i < 20; i++) _t(i)],
          total: 25,
          page: 1,
          hasMore: true,
        ),
      ),
    );
    when(() => repo.page(page: 2, pageSize: any(named: 'pageSize'))).thenAnswer(
      (_) async => ApiResult.success(
        Paged(
          items: [for (var i = 20; i < 25; i++) _t(i)],
          total: 25,
          page: 2,
          hasMore: false,
        ),
      ),
    );

    t.view.physicalSize = const Size(780, 1688);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final router = GoRouter(
      routes: [GoRoute(path: '/', builder: (_, _) => const TicketsPage())],
    );
    addTearDown(router.dispose);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          sampleConfigOverride,
          hiveServiceProvider.overrideWithValue(MemoryHiveService()),
          bootProvider.overrideWith(_Done.new),
          authSessionProvider.overrideWith(_Member.new),
          supportRepositoryProvider.overrideWithValue(repo),
          toastServiceProvider.overrideWithValue(_MockToast()),
          accountBookingsProvider.overrideWith(
            (ref) async => const <AccountBooking>[],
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
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('SR-1000'), findsOneWidget);

    // The end is far below: page 2 isn't asked for yet.
    for (var i = 0; i < 5; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    verifyNever(() => repo.page(page: 2, pageSize: any(named: 'pageSize')));

    // Scroll to the end: page 2 comes in, and only once.
    for (var i = 0; i < 12; i++) {
      await t.drag(find.byType(CustomScrollView), const Offset(0, -600));
      await t.pump(const Duration(milliseconds: 100));
    }
    await t.pump(const Duration(milliseconds: 500));
    verify(() => repo.page(page: 2, pageSize: any(named: 'pageSize')))
        .called(1);
    await t.scrollUntilVisible(
      find.text('SR-1024'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('SR-1024'), findsOneWidget);
    verifyNever(() => repo.page(page: 3, pageSize: any(named: 'pageSize')));

    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(seconds: 1));
  });
}
