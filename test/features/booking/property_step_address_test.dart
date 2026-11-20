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
import 'package:cleany/features/booking/presentation/widgets/form_parts.dart';
import 'package:cleany/core/widgets/buttons.dart';
import 'package:cleany/core/widgets/fields.dart';
import 'package:cleany/features/home/presentation/widgets/location_sheet.dart';
import 'package:cleany/features/bookings/bookings_routes.dart';
import 'package:cleany/features/catalog/data/repositories/sample_catalog_repository.dart';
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

Future<ProviderContainer> _pumpStep3(
  WidgetTester tester, {
  required String lang,
  required String? Function() customer,
}) async {
  tester.view.physicalSize = const Size(360, 1600) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final now = DateTime.utc(2026, 11, 9, 6).millisecondsSinceEpoch;
  final addresses = SampleAddressRepository(
    customerId: customer,
    delay: () async {},
  );
  final repo = SampleBookingRepository(
    catalog: buildSampleCatalog(),
    addresses: addresses,
    customerId: customer,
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
            theme: AppTheme.light(isArabic: lang == 'ar'),
            locale: Locale(lang),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.3)),
              child: child!,
            ),
          );
        },
      ),
    ),
  );
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 700)),
  );
  await _settle(tester);
  router.go(AppRoutes.bookProperty);
  await _settle(tester);
  return container;
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _done(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  for (final lang in ['en', 'ar']) {
    testWidgets('$lang: a saved address is one card with Change; no inline '
        'address fields or map', (tester) async {
      final c = await _pumpStep3(
        tester,
        lang: lang,
        customer: () => noorCustomerId,
      );
      final l = await AppLocalizations.delegate.load(Locale(lang));
      expect(find.byType(BookingAddressCard), findsOneWidget);
      expect(find.text(l.addrChange), findsOneWidget);
      expect(find.text(l.addAddressBtn), findsNothing);
      expect(find.text(l.street), findsNothing);
      final d = c.read(bookingDraftProvider);
      expect(d.addrMode, 'saved');
      expect(d.addressId, isNotNull);
      expect(tester.takeException(), isNull);
      // Change opens "Choose your location".
      tester
          .widget<AppButton>(
            find.ancestor(
              of: find.text(l.addrChange),
              matching: find.byType(AppButton),
            ),
          )
          .onPressed!();
      await _settle(tester);
      expect(find.byType(LocationSheet), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _done(tester);
    });

    testWidgets('$lang: no saved address: one "Add address" button', (
      tester,
    ) async {
      final c = await _pumpStep3(tester, lang: lang, customer: () => 'nobody');
      final l = await AppLocalizations.delegate.load(Locale(lang));
      expect(find.byType(BookingAddressCard), findsNothing);
      expect(find.text(l.addAddressBtn), findsOneWidget);
      expect(c.read(bookingDraftProvider).addressId, isNull);
      expect(tester.takeException(), isNull);
      await _done(tester);
    });

    testWidgets('$lang: paired fields line up with a 2-line label and an '
        'error on one side', (tester) async {
      tester.view.physicalSize = const Size(360, 800) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(isArabic: lang == 'ar'),
          locale: Locale(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: FieldRow(
                fields: [
                  Field(
                    label: 'Number of floors in the whole building',
                    optional: true,
                    error: 'Enter a number',
                    child: const SizedBox(key: ValueKey('a'), height: 48),
                  ),
                  Field(
                    label: 'Units',
                    required: true,
                    child: const SizedBox(key: ValueKey('b'), height: 48),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      final a = tester.getTopLeft(find.byKey(const ValueKey('a'))).dy;
      final b = tester.getTopLeft(find.byKey(const ValueKey('b'))).dy;
      expect(a, b);
      expect(find.text('Enter a number'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('$lang: an optional header keeps "Optional" whole and its '
        'hint under it', (tester) async {
      tester.view.physicalSize = const Size(360, 800) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(isArabic: lang == 'ar'),
          locale: Locale(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(16),
              child: BfLabel(
                'Number of workers',
                req: false,
                sub: 'If you know how many you need',
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      final l = await AppLocalizations.delegate.load(Locale(lang));
      final hint = tester.getTopLeft(
        find.text('If you know how many you need'),
      );
      final opt = tester.getBottomLeft(find.text(l.optional));
      // The hint is a line of its own under the title and its tag.
      expect(hint.dy, greaterThanOrEqualTo(opt.dy));
      expect(find.textContaining('·'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
