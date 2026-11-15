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
import 'package:cleany/features/booking/presentation/widgets/workers_field.dart';
import 'package:cleany/features/bookings/bookings_routes.dart';
import 'package:cleany/features/catalog/data/repositories/sample_catalog_repository.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../test_utils/live_api.dart';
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

/// The server's estimate: Cleany prices `res_move` as 1 worker × 6 h.
class _Priced extends SampleBookingRepository {
  _Priced({
    required super.catalog,
    required super.addresses,
    required super.customerId,
    required super.now,
    required super.delay,
    required super.simulate,
  });

  @override
  FormPrice price(
    BookingPayload p,
    String providerId, {
    String? day,
    String? window,
  }) => FormPrice(
    pricing: 'estimate',
    price: BookingPrice(
      providerId: providerId,
      kind: 'estimate',
      lines: const [],
      hours: 6,
      cleaners: 1,
      subtotal: 390,
      total: 390,
      maxCleaners: 1,
    ),
  );
}

void main() {
  testWidgets('the Property step\'s team note is the server\'s visit, not '
      'the form\'s own guess (A-2)', (tester) async {
    tester.view.physicalSize = const Size(2400, 4000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final now = DateTime.utc(2026, 11, 9, 6).millisecondsSinceEpoch;
    final addresses = SampleAddressRepository(
      customerId: () => noorCustomerId,
      delay: () async {},
    );
    final repo = _Priced(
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
          '${AppRoutes.bookCustomer}?provider=cleany&category=residential_cleaning&types=res_move',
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
    late ProviderContainer container;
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
        child: Builder(
          builder: (context) {
            container = ProviderScope.containerOf(context);
            return MaterialApp.router(
              routerConfig: router,
              theme: AppTheme.light(isArabic: false),
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            );
          },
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
    router.go(AppRoutes.bookProperty);
    await settle();
    final draft = container.read(bookingDraftProvider);
    draft.setP('property_type', 'apartment');
    draft.setP('rooms', 4);
    draft.setP('bathrooms', 3);
    await settle();
    expect(find.text('Property details'), findsOneWidget);
    expect(find.text('About 6 hours with 1 worker'), findsOneWidget);
    expect(find.textContaining('workers'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  test('the team choices stop at the company\'s biggest team (A-3)', () {
    final options = [
      for (final k in ['auto', '1', '2', '3', '4', '5']) {'k': k},
    ];
    expect(WorkersField.choices(options, 1).map((o) => o['k']), ['auto', '1']);
    expect(WorkersField.choices(options, 3).map((o) => o['k']), [
      'auto',
      '1',
      '2',
      '3',
    ]);
    expect(WorkersField.choices(options, null), hasLength(6));
  });

  test('the live form asks the team size with the property, for every '
      'family (A-3)', () {
    useLiveServerKit(latest: true);
    addTearDown(BK.useSampleRules);
    for (final cat in ['residential_cleaning', 'plumbing']) {
      final p = BK.blank()
        ..['service'] = {'category': cat, 'types': <dynamic>[]};
      expect(
        BK.fields('property', p).map((f) => f.k),
        contains('workers'),
        reason: cat,
      );
    }
    expect(BK.opts('workers').first['k'], 'auto');
    expect(
      BK.forCompany(
        BK.L(BK.opts('workers').first, 'en'),
        'Sidra',
        cleany: false,
      ),
      'Let Sidra decide',
    );
  });
}
