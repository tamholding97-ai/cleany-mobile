import 'dart:async';

import 'package:cleany/app/app.dart';
import 'package:cleany/app/providers/app_providers.dart';
import 'package:cleany/app/providers/auth_session_provider.dart';
import 'package:cleany/app/providers/boot_provider.dart';
import 'package:cleany/app/providers/guest_session_provider.dart';
import 'package:cleany/app/providers/loaded_providers.dart';
import 'package:cleany/app/providers/offline_recovery.dart';
import 'package:cleany/app/router/app_router.dart';
import 'package:cleany/app/router/app_routes.dart';
import 'package:cleany/core/constants/app_config.dart';
import 'package:cleany/core/constants/app_environment.dart';
import 'package:cleany/core/services/screen_loader_service.dart';
import 'package:cleany/core/storage/local_storage_keys.dart';
import 'package:cleany/core/utils/connectivity_service.dart';
import 'package:cleany/core/widgets/media.dart';
import 'package:cleany/core/widgets/sheets.dart';
import 'package:cleany/features/auth/domain/entities/user_entity.dart';
import 'package:cleany/features/auth/presentation/viewmodels/current_user_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_utils/hive_test_utils.dart';

/// Owner, release 059e284 in airplane mode: the Search tab stayed on its
/// skeleton for ever. Every route, against the API with no network: once
/// the requests have failed, no skeleton is left on screen and every data
/// screen shows "No internet connection".

class _Offline extends ConnectivityService {
  @override
  Future<bool> hasConnection() async => false;

  @override
  Stream<bool> get onStatusChanged => const Stream.empty();
}

class _Done extends BootController {
  @override
  BootPhase build() => BootPhase.done;
}

class _In extends AuthSessionController {
  @override
  Future<bool> build() async => true;
}

class _GuestOff extends GuestSessionController {
  @override
  Future<bool> build() async => false;
}

class _Noor extends CurrentUserViewModel {
  @override
  Future<UserEntity?> build() async => const UserEntity(
    id: 'u_off',
    name: 'Noor Al-Mansouri',
    email: 'noor@example.com',
    phone: '+974 5512 3456',
    isEmailVerified: true,
  );
}

List<String> _routes() => [
  AppRoutes.homeTab,
  AppRoutes.bookingsTab,
  AppRoutes.shopTab,
  AppRoutes.searchTab,
  AppRoutes.profileTab,
  AppRoutes.services,
  AppRoutes.serviceOf('regular'),
  AppRoutes.maintenance,
  AppRoutes.companies,
  AppRoutes.companyOf('cleany'),
  AppRoutes.categories,
  AppRoutes.categoryOf('cleaning'),
  AppRoutes.kitCategoryOf('residential_cleaning'),
  AppRoutes.bookCustomer,
  AppRoutes.bookService,
  AppRoutes.bookProperty,
  AppRoutes.bookSchedule,
  AppRoutes.bookExtras,
  AppRoutes.bookReview,
  AppRoutes.bookSentOf('b1'),
  AppRoutes.addressForm,
  AppRoutes.bookingOf('b1'),
  AppRoutes.rescheduleOf('b1'),
  AppRoutes.receiptOf('p1'),
  AppRoutes.rateOf('b1'),
  AppRoutes.personal,
  AppRoutes.addresses,
  AppRoutes.payments,
  AppRoutes.security,
  AppRoutes.notifPrefs,
  AppRoutes.deleteAccount,
  AppRoutes.help,
  AppRoutes.tickets,
  AppRoutes.newTicket,
  AppRoutes.ticketOf('t1'),
  AppRoutes.notifications,
  AppRoutes.updates,
  AppRoutes.shopCategoryOf('kitchen'),
  AppRoutes.productOf('p1'),
  AppRoutes.shopSearch,
  AppRoutes.cart,
  AppRoutes.checkout,
  AppRoutes.orderPlacedOf('o1'),
  AppRoutes.shopOrders,
  AppRoutes.shopOrderOf('o1'),
];

/// Forms with nothing to load: they open offline and fail on submit. The
/// new-request form isn't one: its request types come from the API.
const _forms = {
  AppRoutes.addressForm,
  AppRoutes.personal,
  AppRoutes.security,
  AppRoutes.deleteAccount,
};

void main() {
  testWidgets('every route offline: "No internet", never a skeleton', (
    t,
  ) async {
    t.view.physicalSize = const Size(390, 844) * 3;
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final hive = MemoryHiveService();
    await hive.write(SettingsKeys.box, SettingsKeys.locale, 'en');
    final container = ProviderContainer(
      observers: [LoadedProviders.instance],
      retry: noAutoRetry,
      overrides: [
        appConfigProvider.overrideWithValue(
          AppConfig(
            apiBaseUrl: 'https://example.invalid/api/v1',
            apiTimeout: const Duration(seconds: 1),
            environment: AppEnvironment.dev,
          ),
        ),
        hiveServiceProvider.overrideWithValue(hive),
        connectivityServiceProvider.overrideWithValue(_Offline()),
        bootProvider.overrideWith(_Done.new),
        authSessionProvider.overrideWith(_In.new),
        guestSessionProvider.overrideWith(_GuestOff.new),
        currentUserProvider.overrideWith(_Noor.new),
      ],
    );
    await t.pumpWidget(
      UncontrolledProviderScope(container: container, child: const App()),
    );
    Future<void> settle() async {
      for (var i = 0; i < 30; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    await settle();
    final router = container.read(appRouterProvider);
    final stuck = <String>[];
    final silent = <String>[];
    for (final route in _routes()) {
      final ctx = ScreenLoaderService.navigatorKey.currentContext;
      if (ctx != null) closeAllSheets(ctx);
      router.go(route);
      await settle();
      if (find.byType(Skeleton).evaluate().isNotEmpty) stuck.add(route);
      if (!_forms.contains(route) &&
          find
              .textContaining('No internet', skipOffstage: false)
              .evaluate()
              .isEmpty) {
        silent.add(route);
      }
    }
    await t.pumpWidget(const SizedBox.shrink());
    container.dispose();
    await t.pump(const Duration(seconds: 10));
    expect(
      stuck,
      isEmpty,
      reason: 'Still a skeleton offline:\n${stuck.join('\n')}',
    );
    expect(
      silent,
      isEmpty,
      reason: 'No "No internet" state offline:\n${silent.join('\n')}',
    );
  }, timeout: const Timeout(Duration(minutes: 5)));
}
