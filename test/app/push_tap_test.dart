import 'dart:async';

import 'package:cleany/app/providers/app_providers.dart';
import 'package:cleany/app/providers/auth_session_provider.dart';
import 'package:cleany/app/providers/boot_provider.dart';
import 'package:cleany/app/providers/guest_session_provider.dart';
import 'package:cleany/app/providers/push_tap_provider.dart';
import 'package:cleany/app/router/app_page.dart';
import 'package:cleany/app/router/app_router.dart';
import 'package:cleany/app/router/app_routes.dart';
import 'package:cleany/core/network/api_result.dart';
import 'package:cleany/core/network/paged.dart';
import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/features/updates/data/datasources/inbox_remote_data_source.dart';
import 'package:cleany/features/updates/domain/entities/inbox_entities.dart';
import 'package:cleany/features/updates/domain/repositories/inbox_repository.dart';
import 'package:cleany/features/updates/presentation/notification_target.dart';
import 'package:cleany/features/updates/presentation/providers/inbox_providers.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_utils/hive_test_utils.dart';
import '../test_utils/sample_config.dart';

/// The session, resolved when the test says so (a cold start's).
class _Session extends AuthSessionController {
  _Session(this._first);

  final Future<bool> _first;

  @override
  Future<bool> build() => _first;

  void signIn() => state = const AsyncData(true);
}

class _NoGuest extends GuestSessionController {
  @override
  Future<bool> build() async => false;
}

class _Booted extends BootController {
  @override
  BootPhase build() => BootPhase.done;
}

/// Records what was marked read; no inbox to show.
class _Inbox implements InboxRepository {
  final reads = <String>[];

  @override
  Future<void> read(String id) async => reads.add(id);

  @override
  Future<ApiResult<InboxState>> load({required bool signedIn}) =>
      Completer<ApiResult<InboxState>>().future;

  @override
  Future<ApiResult<Paged<AppNotification>>> notifications(int page) =>
      Completer<ApiResult<Paged<AppNotification>>>().future;

  @override
  Future<ApiResult<Paged<({FeedItem item, DateTime at})>>> feed(int page) =>
      Completer<ApiResult<Paged<({FeedItem item, DateTime at})>>>().future;

  @override
  AppNotification? add(AppNotification draft) => null;

  @override
  Future<void> readAll() async {}

  @override
  Future<void> markFeedSeen(DateTime at) async {}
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

// The push's `data` (InboxItem.data plus notificationId, kind, group).
const _booking = {
  'notificationId': 'n1',
  'kind': 'team_on_the_way',
  'group': 'bookings',
  'screen': 'booking',
  'bookingId': 'b42',
  'ref': 'CLN-40042',
};
const _shop = {
  'notificationId': 'n2',
  'kind': 'shop_out',
  'group': 'shop',
  'screen': 'shop_order',
  'shopOrderId': 'o142',
  'ref': 'CS-2026-0142',
};
const _support = {
  'notificationId': 'n3',
  'kind': 'support_request',
  'group': 'support',
  'screen': 'support_request',
  'supportRequestId': 's7',
};
const _unknown = {
  'notificationId': 'n4',
  'kind': 'something_new',
  'screen': 'wallet',
};

void main() {
  group('the same target as the inbox', () {
    String? of(Map<String, String> data) =>
        notificationTarget(notificationFromPush(data))?.location;

    test('booking, shop order, support request', () {
      expect(of(_booking), AppRoutes.bookingOf('b42'));
      expect(of(_shop), AppRoutes.shopOrderOf('o142'));
      expect(of(_support), AppRoutes.ticketOf('s7'));
    });

    test('an update opens the updates; anything else: nothing', () {
      expect(
        of(const {'screen': 'update', 'updateId': 'u1'}),
        AppRoutes.updates,
      );
      expect(of(_unknown), isNull);
    });

    test('the push keeps its notice id, group and kind', () {
      final n = notificationFromPush(_shop);
      expect(n.id, 'n2');
      expect(n.category, 'shop');
      expect(n.kind, 'shop_out');
    });

    test('the server\'s noticeId (16 Nov) is the notice marked read', () {
      final n = notificationFromPush({
        'noticeId': 'n77',
        'kind': 'booking_confirmed',
        'bookingId': 'b1',
      });
      expect(n.id, 'n77');
      expect(n.kind, 'booking_confirmed');
    });
  });

  group('tapping a push', () {
    late Completer<bool> session;
    late _Inbox inbox;

    Future<ProviderContainer> start(WidgetTester tester) async {
      await tester.runAsync(_loadFonts);
      tester.view.physicalSize = const Size(780, 1688);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final container = ProviderContainer(
        overrides: [
          sampleConfigOverride,
          hiveServiceProvider.overrideWithValue(MemoryHiveService()),
          authSessionProvider.overrideWith(() => _Session(session.future)),
          guestSessionProvider.overrideWith(_NoGuest.new),
          bootProvider.overrideWith(_Booted.new),
          inboxRepositoryProvider.overrideWithValue(inbox),
        ],
      );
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
      return container;
    }

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    Future<void> finish(WidgetTester tester, ProviderContainer c) async {
      await tester.pumpWidget(const SizedBox());
      c.dispose();
      await tester.pump(const Duration(seconds: 10));
    }

    String path(ProviderContainer c) => topPathOf(c.read(appRouterProvider));

    // Made inside each test, in its fake-async zone (a completer from
    // setUp completes outside it).
    void fresh() {
      session = Completer<bool>();
      inbox = _Inbox();
    }

    for (final (name, data, to) in [
      ('a booking push', _booking, AppRoutes.bookingOf('b42')),
      ('a shop order push', _shop, AppRoutes.shopOrderOf('o142')),
      ('a support push', _support, AppRoutes.ticketOf('s7')),
      ('an unknown screen', _unknown, AppRoutes.notifications),
    ]) {
      testWidgets('background: $name opens its page, read', (tester) async {
        fresh();
        session.complete(true);
        final c = await start(tester);
        await settle(tester);
        expect(path(c), AppRoutes.homeTab);
        c.read(pushTapProvider).open(data);
        await settle(tester);
        expect(path(c), to);
        expect(inbox.reads, [data['notificationId']]);
        await finish(tester, c);
      });
    }

    testWidgets('cold start: kept until the session is known, over Home', (
      tester,
    ) async {
      fresh();
      final c = await start(tester);
      // The launch notification comes before the session is read.
      c.read(pushTapProvider).open(_shop);
      await settle(tester);
      expect(path(c), AppRoutes.start);
      session.complete(true);
      await settle(tester);
      expect(path(c), AppRoutes.shopOrderOf('o142'));
      // Back goes Home.
      c.read(appRouterProvider).pop();
      await settle(tester);
      expect(path(c), AppRoutes.homeTab);
      expect(inbox.reads, ['n2']);
      await finish(tester, c);
    });

    testWidgets('signed out: opened after signing in', (tester) async {
      fresh();
      session.complete(false);
      final c = await start(tester);
      await settle(tester);
      expect(path(c), AppRoutes.welcome);
      c.read(pushTapProvider).open(_booking);
      await settle(tester);
      expect(path(c), AppRoutes.welcome);
      expect(inbox.reads, isEmpty);
      (c.read(authSessionProvider.notifier) as _Session).signIn();
      await settle(tester);
      expect(path(c), AppRoutes.bookingOf('b42'));
      expect(inbox.reads, ['n1']);
      await finish(tester, c);
    });
  });
}
