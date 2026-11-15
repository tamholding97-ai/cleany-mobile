import 'dart:async';

import 'package:cleany/app/providers/api_mode_provider.dart';
import 'package:cleany/app/providers/app_providers.dart';
import 'package:cleany/app/providers/auth_session_provider.dart';
import 'package:cleany/app/providers/loaded_providers.dart';
import 'package:cleany/app/providers/offline_recovery.dart';
import 'package:cleany/core/network/network_exception.dart';
import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/core/utils/connectivity_service.dart';
import 'package:cleany/core/widgets/app_error.dart';
import 'package:cleany/features/auth/domain/entities/user_entity.dart';
import 'package:cleany/features/auth/presentation/viewmodels/current_user_viewmodel.dart';
import 'package:cleany/features/bookings/presentation/pages/bookings_page.dart';
import 'package:cleany/features/catalog/domain/entities/catalog.dart';
import 'package:cleany/features/home/presentation/pages/home_page.dart';
import 'package:cleany/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:cleany/features/support/domain/entities/support_entities.dart';
import 'package:cleany/features/support/presentation/pages/help_page.dart';
import 'package:cleany/features/support/presentation/providers/support_providers.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_utils/hive_test_utils.dart';
import '../test_utils/live_api.dart';
import '../test_utils/sample_config.dart';

/// The device's network, switched by the test.
class _Net extends ConnectivityService {
  bool online = false;
  final _changes = StreamController<bool>.broadcast();

  void set(bool v) {
    online = v;
    _changes.add(v);
  }

  @override
  Future<bool> hasConnection() async => online;

  @override
  Stream<bool> get onStatusChanged => _changes.stream;
}

class _SignedIn extends AuthSessionController {
  @override
  Future<bool> build() async => true;
}

class _Noor extends CurrentUserViewModel {
  @override
  Future<UserEntity?> build() async => const UserEntity(
    id: 'u_offline',
    name: 'Noor',
    email: 'noor@example.com',
    phone: '+974 5512 3456',
    isEmailVerified: true,
  );
}

/// QA (release 61f44bc): airplane mode, force-stop, launch: Bookings
/// stayed on its shimmer for ever, still after reconnecting.
void main() {
  late _Net net;
  late Catalog catalog;

  setUpAll(() => catalog = liveCatalog());

  Future<void> pump(WidgetTester t, Widget page, {bool api = false}) async {
    t.view.physicalSize = const Size(780, 1688);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        observers: [LoadedProviders.instance],
        retry: noAutoRetry,
        overrides: [
          sampleConfigOverride,
          if (api) useApiProvider.overrideWithValue(true),
          hiveServiceProvider.overrideWithValue(MemoryHiveService()),
          connectivityServiceProvider.overrideWithValue(net),
          authSessionProvider.overrideWith(_SignedIn.new),
          currentUserProvider.overrideWith(_Noor.new),
          catalogProvider.overrideWith((ref) async {
            if (!net.online) throw const NoInternetException();
            return catalog;
          }),
          helpContentProvider.overrideWith((ref) async {
            if (!net.online) throw const NoInternetException();
            return const HelpContent(
              faqs: [
                HelpFaq(id: 'f1', question: 'How do I pay?', answer: 'Cash.'),
              ],
            );
          }),
        ],
        child: MaterialApp(
          theme: AppTheme.light(isArabic: false),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ConnectivityRecovery(child: page),
        ),
      ),
    );
    await settle(t);
  }

  setUp(() => net = _Net());

  testWidgets('Bookings: offline state, then loads on reconnect', (t) async {
    await pump(t, const BookingsPage());
    expect(find.byType(AppError), findsOneWidget);
    expect(find.text('No internet connection'), findsWidgets);
    net.set(true);
    await settle(t);
    expect(find.byType(AppError), findsNothing);
    await finish(t);
  });

  testWidgets('Help: offline state, then loads on reconnect', (t) async {
    await pump(t, const HelpPage(), api: true);
    expect(find.byType(AppError), findsOneWidget);
    net.set(true);
    await settle(t);
    expect(find.byType(AppError), findsNothing);
    expect(find.text('How do I pay?'), findsOneWidget);
    await finish(t);
  });

  testWidgets('Home: offline state, then loads on reconnect', (t) async {
    await pump(t, const HomePage());
    expect(find.byType(AppError), findsOneWidget);
    net.set(true);
    await settle(t);
    expect(find.byType(AppError), findsNothing);
    await finish(t);
  });

  testWidgets('Retry while still offline keeps the offline state', (t) async {
    await pump(t, const BookingsPage());
    await t.tap(find.text('Retry').first);
    await settle(t);
    expect(find.byType(AppError), findsOneWidget);
    await finish(t);
  });
}

Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 10; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> finish(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 10));
}
