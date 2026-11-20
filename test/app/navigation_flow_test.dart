import 'dart:async';

import 'package:cleany/app/providers/app_providers.dart';
import 'package:cleany/app/providers/auth_session_provider.dart';
import 'package:cleany/app/providers/boot_provider.dart';
import 'package:cleany/app/providers/guest_session_provider.dart';
import 'package:cleany/app/providers/loaded_providers.dart';
import 'package:cleany/app/providers/session_reset_provider.dart';
import 'package:cleany/app/router/app_page.dart';
import 'package:cleany/app/router/app_router.dart';
import 'package:cleany/app/router/app_routes.dart';
import 'package:cleany/app/router/pending_link.dart';
import 'package:cleany/core/storage/local_storage_keys.dart';
import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/core/widgets/bars.dart';
import 'package:cleany/features/auth/domain/entities/user_entity.dart';
import 'package:cleany/features/auth/presentation/pages/welcome_page.dart';
import 'package:cleany/features/auth/presentation/viewmodels/current_user_viewmodel.dart';
import 'package:cleany/features/booking/presentation/providers/booking_providers.dart';
import 'package:cleany/features/catalog/presentation/pages/services_page.dart';
import 'package:cleany/features/shop/presentation/providers/shop_providers.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../test_utils/hive_test_utils.dart';
import '../test_utils/sample_config.dart';

/// The router, the two nested shells and the guest flag. Sessions are
/// faked: this is about where pages land.
class _NoSession extends AuthSessionController {
  @override
  Future<bool> build() async => false;
}

class _Guest extends GuestSessionController {
  @override
  Future<bool> build() async => false;

  @override
  Future<void> continueAsGuest() async => state = const AsyncData(true);

  @override
  Future<void> leave() async => state = const AsyncData(false);
}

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

void main() {
  Future<ProviderContainer> start(
    WidgetTester tester, {
    bool member = false,
  }) async {
    await tester.runAsync(_loadFonts);
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        sampleConfigOverride,
        hiveServiceProvider.overrideWithValue(MemoryHiveService()),
        authSessionProvider.overrideWith(member ? _Member.new : _NoSession.new),
        guestSessionProvider.overrideWith(_Guest.new),
        bootProvider.overrideWith(_Booted.new),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) => MaterialApp.router(
            routerConfig: ref.watch(appRouterProvider),
            theme: AppTheme.light(isArabic: false),
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    return container;
  }

  String path(ProviderContainer c) => topPathOf(c.read(appRouterProvider));

  AppTabBar bar(WidgetTester t) => t.widget<AppTabBar>(find.byType(AppTabBar));

  testWidgets('starts at Welcome, with no tab bar showing', (tester) async {
    final c = await start(tester);
    expect(path(c), AppRoutes.welcome);
    expect(find.byType(WelcomePage), findsOneWidget);
    expect(bar(tester).visible, isFalse);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> finish(WidgetTester tester, ProviderContainer c) async {
    await tester.pumpWidget(const SizedBox());
    c.dispose();
    await tester.pump(const Duration(seconds: 10));
  }

  test(
    'the booking samples can ask who is here after a session reset',
    () async {
      final c = ProviderContainer(
        observers: [LoadedProviders.instance],
        overrides: [
          sampleConfigOverride,
          hiveServiceProvider.overrideWithValue(MemoryHiveService()),
          authSessionProvider.overrideWith(_NoSession.new),
          currentUserProvider.overrideWith(_Nobody.new),
        ],
      );
      addTearDown(c.dispose);
      c.read(sessionResetProvider);
      await c.read(authSessionProvider.future);
      final customerId = c.read(bookingCustomerIdProvider);
      final shop = c.read(shopRepositoryProvider);
      c.read(authSessionProvider.notifier).markLoggedIn();
      await Future<void>.delayed(Duration.zero);
      expect(customerId, returnsNormally);
      expect(c.read(shopRepositoryProvider), same(shop));
    },
  );

  test('a session starting or ending does not bring the splash back', () async {
    final c = ProviderContainer(
      observers: [LoadedProviders.instance],
      overrides: [
        sampleConfigOverride,
        hiveServiceProvider.overrideWithValue(MemoryHiveService()),
        authSessionProvider.overrideWith(_NoSession.new),
      ],
    );
    addTearDown(c.dispose);
    c.read(sessionResetProvider);
    await c.read(authSessionProvider.future);
    c.read(bootProvider.notifier).set(BootPhase.done);
    c.read(authSessionProvider.notifier).markLoggedIn();
    await Future<void>.delayed(Duration.zero);
    expect(c.read(bootProvider), BootPhase.done);
  });

  test('who is here is unknown until the session and profile arrive', () async {
    final session = Completer<bool>();
    final profile = Completer<UserEntity?>();
    final c = ProviderContainer(
      overrides: [
        sampleConfigOverride,
        authSessionProvider.overrideWith(() => _Pending(session.future)),
        currentUserProvider.overrideWith(() => _PendingUser(profile.future)),
      ],
    );
    addTearDown(c.dispose);
    c.listen(visitorKnownProvider, (_, _) {});
    expect(c.read(visitorKnownProvider), isFalse);
    session.complete(true);
    await c.read(authSessionProvider.future);
    expect(c.read(visitorKnownProvider), isFalse);
    profile.complete(null);
    await c.read(currentUserProvider.future);
    expect(c.read(visitorKnownProvider), isTrue);
  });

  test('signing in: not a guest while the profile loads', () async {
    final profile = Completer<UserEntity?>();
    final c = ProviderContainer(
      overrides: [
        sampleConfigOverride,
        hiveServiceProvider.overrideWithValue(MemoryHiveService()),
        authSessionProvider.overrideWith(_NoSession.new),
        currentUserProvider.overrideWith(
          () => _UserAfterSignIn(profile.future),
        ),
      ],
    );
    addTearDown(c.dispose);
    c.listen(visitorKnownProvider, (_, _) {});
    await c.read(currentUserProvider.future);
    expect(c.read(visitorKnownProvider), isTrue);
    c.read(authSessionProvider.notifier).markLoggedIn();
    await Future<void>.delayed(Duration.zero);
    // The old "nobody" is still the provider's value while it reloads:
    // that mustn't read as a known guest.
    expect(c.read(visitorKnownProvider), isFalse);
    profile.complete(null);
    await c.read(currentUserProvider.future);
    expect(c.read(visitorKnownProvider), isTrue);
  });

  test('a guest who signed in is no longer a guest', () async {
    final hive = MemoryHiveService();
    await hive.write(SettingsKeys.box, SettingsKeys.guest, true);
    final c = ProviderContainer(
      overrides: [
        sampleConfigOverride,
        hiveServiceProvider.overrideWithValue(hive),
        authSessionProvider.overrideWith(_Member.new),
      ],
    );
    addTearDown(c.dispose);
    expect(await c.read(guestSessionProvider.future), isFalse);
    expect(
      await hive.read<bool>(SettingsKeys.box, SettingsKeys.guest),
      isFalse,
    );
  });

  testWidgets('a push keeps the state of the page underneath', (tester) async {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          pageBuilder: (context, s) =>
              AppPage(key: s.pageKey, child: const _Probe()),
        ),
        GoRoute(
          path: '/next',
          pageBuilder: (context, s) =>
              AppPage(key: s.pageKey, child: const SizedBox.expand()),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pump();
    final before = tester.state(find.byType(_Probe));
    router.push('/next');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    router.pop();
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(tester.state(find.byType(_Probe)), same(before));
  });

  testWidgets('signing in over the tabs leaves the auth pages for the link', (
    tester,
  ) async {
    final c = await start(tester);
    await tester.tap(find.text('Continue as guest'));
    await settle(tester);
    final router = c.read(appRouterProvider);
    c.read(pendingLinkProvider.notifier).keep(AppRoutes.services);
    router.push('${AppRoutes.authGate}?reason=book');
    await settle(tester);
    router.push(AppRoutes.signIn);
    await settle(tester);
    c.read(authSessionProvider.notifier).markLoggedIn();
    await settle(tester);
    await settle(tester);
    expect(path(c), AppRoutes.services);
    expect(c.read(pendingLinkProvider), isNull);
    expect(find.byType(ServicesPage), findsOneWidget);
    await finish(tester, c);
  });

  testWidgets('leaving guest mode from Profile keeps no link to reopen', (
    tester,
  ) async {
    final c = await start(tester);
    await tester.tap(find.text('Continue as guest'));
    await settle(tester);
    c.read(appRouterProvider).go(AppRoutes.profileTab);
    await settle(tester);
    await c.read(guestSessionProvider.notifier).leave();
    await settle(tester);
    expect(path(c), AppRoutes.welcome);
    expect(c.read(pendingLinkProvider), isNull);
    await finish(tester, c);
  });

  testWidgets('signing out from Profile keeps no link to reopen', (
    tester,
  ) async {
    final c = await start(tester, member: true);
    c.read(appRouterProvider).go(AppRoutes.profileTab);
    await settle(tester);
    c.read(authSessionProvider.notifier).handleSessionExpired();
    await settle(tester);
    expect(path(c), AppRoutes.welcome);
    expect(c.read(pendingLinkProvider), isNull);
    await finish(tester, c);
  });

  testWidgets('a members-only link opened signed out is still kept', (
    tester,
  ) async {
    final c = await start(tester);
    c.read(appRouterProvider).go(AppRoutes.bookingsTab);
    await settle(tester);
    expect(path(c), AppRoutes.welcome);
    expect(c.read(pendingLinkProvider), AppRoutes.bookingsTab);
    await finish(tester, c);
  });

  testWidgets('a guest gets the tabs; pushes hide them; back returns', (
    tester,
  ) async {
    final c = await start(tester);
    await tester.tap(find.text('Continue as guest'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(path(c), AppRoutes.homeTab);
    expect(bar(tester).visible, isTrue);

    // Switching tab keeps the frame's bar.
    await tester.tap(find.text('Shop'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(path(c), AppRoutes.shopTab);
    expect(bar(tester).index, 2);

    // A pushed page goes over the tabs and the bar leaves.
    final context = tester.element(find.byType(AppTabBar));
    context.pushTo(AppRoutes.services);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ServicesPage), findsOneWidget);
    expect(bar(tester).visible, isFalse);

    c.read(appRouterProvider).pop();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(path(c), AppRoutes.shopTab);
    expect(bar(tester).visible, isTrue);
    await tester.pumpWidget(const SizedBox());
    // Home's sample bookings and the shop keep timers until the container goes.
    c.dispose();
    await tester.pump(const Duration(seconds: 10));
  });
}

class _Pending extends AuthSessionController {
  _Pending(this.value);

  final Future<bool> value;

  @override
  Future<bool> build() => value;
}

class _UserAfterSignIn extends CurrentUserViewModel {
  _UserAfterSignIn(this.value);

  final Future<UserEntity?> value;

  @override
  Future<UserEntity?> build() async {
    final inNow = await ref.watch(authSessionProvider.future);
    return inNow ? value : null;
  }
}

class _PendingUser extends CurrentUserViewModel {
  _PendingUser(this.value);

  final Future<UserEntity?> value;

  @override
  Future<UserEntity?> build() => value;
}

class _Nobody extends CurrentUserViewModel {
  @override
  Future<UserEntity?> build() async => null;
}

class _Member extends AuthSessionController {
  @override
  Future<bool> build() async => true;
}

class _Probe extends StatefulWidget {
  const _Probe();

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

class _Booted extends BootController {
  @override
  BootPhase build() => BootPhase.done;
}
