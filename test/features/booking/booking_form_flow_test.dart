import 'package:cleany/app/providers/auth_session_provider.dart';
import 'package:cleany/app/router/app_page.dart';
import 'package:cleany/app/router/app_routes.dart';
import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/features/auth/domain/entities/user_entity.dart';
import 'package:cleany/features/auth/presentation/viewmodels/current_user_viewmodel.dart';
import 'package:cleany/features/booking/booking_routes.dart';
import 'package:cleany/features/booking/data/repositories/sample_address_repository.dart';
import 'package:cleany/features/booking/data/repositories/sample_booking_repository.dart';
import 'package:cleany/features/booking/domain/repositories/booking_repository.dart';
import 'package:cleany/features/booking/presentation/providers/booking_providers.dart';
import 'package:cleany/features/bookings/bookings_routes.dart';
import 'package:cleany/features/catalog/data/repositories/sample_catalog_repository.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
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

void main() {
  testWidgets('a request goes from step 01 to request received and moves on', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(2400, 4000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    // Monday morning in Doha.
    var now = DateTime.utc(2026, 11, 9, 6).millisecondsSinceEpoch;
    final addresses = SampleAddressRepository(
      customerId: () => noorCustomerId,
      delay: () async {},
    );
    final repo = SampleBookingRepository(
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

    Future<void> realGap() => tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 520)),
    );

    Future<void> next() async {
      await realGap();
      await tester.tap(find.text('Continue').last, warnIfMissed: false);
      await settle();
    }

    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 700)),
    );
    await settle();
    expect(find.text('Customer details'), findsOneWidget);
    final draft = container.read(bookingDraftProvider);
    expect((draft.p['customer'] as Map)['name'], 'Noor');

    await next();
    expect(find.text('Select service'), findsOneWidget);
    // The chosen service reads as checked to a screen reader (QA B #21).
    final semantics = tester.ensureSemantics();
    final node = tester.getSemantics(
      find.ancestor(
        of: find.text('Regular home cleaning').last,
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.checked != null,
        ),
      ),
    );
    expect(node.getSemanticsData().hasFlag(SemanticsFlag.isChecked), isTrue);
    semantics.dispose();
    await next();
    expect(find.text('Property details'), findsOneWidget);
    // Stays on the step until what's required is answered.
    await next();
    expect(find.text('Property details'), findsOneWidget);
    await tester.tap(find.text('One-time').first, warnIfMissed: false);
    draft.setP('rooms', 2);
    draft.setP('bathrooms', 2);
    await settle();
    expect(draft.addressId, 'a_home');
    await next();
    expect(find.text('Schedule'), findsOneWidget);
    draft.setP('date', '2026-11-11');
    await settle();
    await tester.tap(find.text('Morning').first, warnIfMissed: false);
    await settle();
    await next();
    expect(find.text('Additional requirements'), findsOneWidget);
    await next();
    expect(find.text('Review & confirm'), findsOneWidget);

    // Without consent it stays.
    await realGap();
    await tester.tap(find.text('Confirm booking request'), warnIfMissed: false);
    await settle();
    expect(find.text('Review & confirm'), findsOneWidget);
    expect(find.text('Please fill this in'), findsWidgets);

    // Ticking clears the error at once (QA B #4).
    draft.setP('consent', true);
    await settle();
    expect(find.text('Please fill this in'), findsNothing);
    await realGap();
    await tester.tap(find.text('Confirm booking request'), warnIfMissed: false);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await settle();
    await settle();
    expect(find.text('CLN-40231'), findsOneWidget);
    final b = repo.list().firstWhere((x) => x.ref == 'CLN-40231');
    expect(b.status, 'received');
    expect(find.text('Confirming the arrival time'), findsOneWidget);

    now += 6000;
    repo.tick();
    await settle();
    expect(b.status, 'confirmed');
    expect(find.text('Confirming the arrival time'), findsNothing);
  });

  testWidgets(
    'a saved address picked before the property step fills the form',
    (tester) async {
      tester.view.physicalSize = const Size(2400, 4000);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final addresses = SampleAddressRepository(
        customerId: () => noorCustomerId,
        delay: () async {},
      );
      final router = GoRouter(
        initialLocation: AppRoutes.bookProperty,
        routes: bookingRoutes,
      );
      addTearDown(router.dispose);
      final container = ProviderContainer(
        overrides: [
          sampleConfigOverride,
          authSessionProvider.overrideWith(_SignedIn.new),
          currentUserProvider.overrideWith(_Noor.new),
          addressRepositoryProvider.overrideWithValue(addresses),
        ],
      );
      addTearDown(container.dispose);
      container
          .read(bookingDraftProvider)
          .start(
            payload: payloadFor(category: 'deep_cleaning'),
            provider: 'cleany',
            addressId: 'a_office',
          );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.light(isArabic: false),
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      final location =
          container.read(bookingDraftProvider).p['location'] as Map;
      expect(location['area'], isNotNull);
      expect(location['street'], '301');
      // Step 3 has no Google Maps link field and no "use my current
      // location": the saved address's pin is the place (owner, 15 Nov).
      expect(find.textContaining('Google Maps'), findsNothing);
      expect(find.text('Use my current location'), findsNothing);
      await tester.pumpWidget(const SizedBox());
      container.dispose();
      await tester.pump(const Duration(seconds: 1));
    },
  );

  testWidgets('Continue on step 3 with rooms not set shows why under the '
      'rooms (QA r5: it did nothing)', (tester) async {
    tester.view.physicalSize = const Size(2400, 4000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: AppRoutes.bookProperty,
      routes: [...bookingRoutes, ...bookingsRoutes],
    );
    addTearDown(router.dispose);
    final container = ProviderContainer(
      overrides: [
        sampleConfigOverride,
        authSessionProvider.overrideWith(_SignedIn.new),
        currentUserProvider.overrideWith(_Noor.new),
      ],
    );
    addTearDown(container.dispose);
    final p = payloadFor(category: 'residential_cleaning');
    (p['property'] as Map)['property_type'] = 'apartment';
    container.read(bookingDraftProvider).start(payload: p, provider: 'cleany');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(isArabic: false),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    final l = await AppLocalizations.delegate.load(const Locale('en'));
    await tester.tap(find.text(l.continueLabel).last);
    await tester.pump(const Duration(milliseconds: 400));
    // The rooms block carries the error.
    final rooms = find.ancestor(
      of: find.textContaining('rooms', findRichText: true).first,
      matching: find.byType(Column),
    );
    expect(
      find.descendant(of: rooms.first, matching: find.text(l.bfERequired)),
      findsWidgets,
    );
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('Book again: step 1 takes the account\'s details when the '
      'earlier answers are empty (QA r5)', (tester) async {
    tester.view.physicalSize = const Size(2400, 4000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: AppRoutes.bookCustomer,
      routes: [...bookingRoutes, ...bookingsRoutes],
    );
    addTearDown(router.dispose);
    final container = ProviderContainer(
      overrides: [
        sampleConfigOverride,
        authSessionProvider.overrideWith(_SignedIn.new),
        currentUserProvider.overrideWith(_Noor.new),
      ],
    );
    addTearDown(container.dispose);
    final p = payloadFor(category: 'deep_cleaning');
    (p['customer'] as Map)
      ..['name'] = ''
      ..['mobile'] = ''
      ..['email'] = '';
    container.read(bookingDraftProvider).start(payload: p, provider: 'sidra');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(isArabic: false),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    final c = container.read(bookingDraftProvider).p['customer'] as Map;
    expect('${c['name']}', isNotEmpty);
    expect('${c['email']}', isNotEmpty);
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await tester.pump(const Duration(seconds: 1));
  });
}
