import 'package:cleany/app/providers/auth_session_provider.dart';
import 'package:cleany/app/router/app_page.dart';
import 'package:cleany/app/router/app_routes.dart';
import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/features/auth/domain/entities/user_entity.dart';
import 'package:cleany/features/auth/presentation/viewmodels/current_user_viewmodel.dart';
import 'package:cleany/features/booking/booking_routes.dart';
import 'package:cleany/features/booking/data/repositories/sample_address_repository.dart';
import 'package:cleany/features/booking/data/repositories/sample_booking_repository.dart';
import 'package:cleany/features/booking/domain/entities/booking_entities.dart';
import 'package:cleany/features/booking/domain/kit/booking_kit.dart';
import 'package:cleany/features/booking/domain/repositories/booking_repository.dart';
import 'package:cleany/features/booking/presentation/providers/booking_providers.dart';
import 'package:cleany/features/bookings/bookings_routes.dart';
import 'package:cleany/features/catalog/data/repositories/sample_catalog_repository.dart';
import 'package:cleany/core/widgets/media.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../test_utils/sample_config.dart';

class _SignedIn extends AuthSessionController {
  @override
  Future<bool> build() async => true;
}

class _Noor extends CurrentUserViewModel {
  @override
  Future<UserEntity?> build() async => const UserEntity(
    id: '1',
    name: 'Noor',
    email: 'noor@example.com',
    phone: '+974 5512 3456',
    isEmailVerified: true,
  );
}

/// Availability not in yet (API mode, `/availability` still loading).
class _Loading extends SampleBookingRepository {
  _Loading({
    required super.catalog,
    required super.addresses,
    required super.customerId,
    required super.now,
    required super.delay,
    required super.simulate,
  });

  bool loading = true;
  bool tooLong = false;

  @override
  bool availabilityPending(BookingPayload p, String providerId) => loading;

  @override
  bool visitTooLong(BookingPayload p, String providerId) => tooLong;

  @override
  EarliestWindowInfo? earliest(BookingPayload p, String providerId) => null;
}

void main() {
  testWidgets('step 4 shows a placeholder, not "No team is free", until the '
      'free times are in (QA B #2)', (tester) async {
    tester.view.physicalSize = const Size(2400, 4000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final now = DateTime.utc(2026, 11, 9, 6).millisecondsSinceEpoch;
    final addresses = SampleAddressRepository(
      customerId: () => noorCustomerId,
      delay: () async {},
    );
    final repo = _Loading(
      catalog: buildSampleCatalog(),
      addresses: addresses,
      customerId: () => noorCustomerId,
      now: () => now,
      delay: (_, _) async {},
      simulate: false,
    );
    addTearDown(repo.dispose);
    final router = GoRouter(
      initialLocation:
          '${AppRoutes.bookCustomer}?provider=cleany&category=residential_cleaning&types=res_regular',
      routes: [
        GoRoute(
          path: AppRoutes.homeTab,
          pageBuilder: (_, s) =>
              AppPage(key: s.pageKey, child: const SizedBox.expand()),
        ),
        ...bookingRoutes,
        ...bookingsRoutes,
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sampleConfigOverride,
          authSessionProvider.overrideWith(_SignedIn.new),
          currentUserProvider.overrideWith(_Noor.new),
          bookingClockProvider.overrideWithValue(() => now),
          addressRepositoryProvider.overrideWithValue(addresses),
          bookingRepositoryProvider.overrideWith(
            (ref) async => repo as BookingRepository,
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(isArabic: false),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    Future<void> settle() async {
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 700)),
    );
    await settle();
    router.go(AppRoutes.bookSchedule);
    await settle();
    expect(find.textContaining('No team is free'), findsNothing);
    expect(find.byType(Skeleton), findsWidgets);
    // A real answer with nothing free: now it says so.
    repo.loading = false;
    router.go(AppRoutes.bookExtras);
    await settle();
    router.go(AppRoutes.bookSchedule);
    await settle();
    expect(find.textContaining('No team is free'), findsOneWidget);
    // C153: too long for one visit: said plainly, no "No team".
    repo.tooLong = true;
    router.go(AppRoutes.bookExtras);
    await settle();
    router.go(AppRoutes.bookSchedule);
    await settle();
    expect(find.textContaining('Too long for one visit with'), findsOneWidget);
    expect(find.textContaining('No team is free'), findsNothing);
    // Continue: no generic field error under the note.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 600)),
    );
    await tester.tap(find.text('Continue').last, warnIfMissed: false);
    await settle();
    expect(find.text('Please fill this in'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
