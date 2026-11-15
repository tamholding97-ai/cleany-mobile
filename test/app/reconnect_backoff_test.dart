import 'dart:async';

import 'package:cleany/app/providers/app_providers.dart';
import 'package:cleany/app/providers/boot_provider.dart';
import 'package:cleany/app/providers/loaded_providers.dart';
import 'package:cleany/app/providers/offline_recovery.dart';
import 'package:cleany/core/network/network_exception.dart';
import 'package:cleany/core/utils/connectivity_service.dart';
import 'package:cleany/features/booking/data/datasources/address_remote_data_source.dart';
import 'package:cleany/features/booking/data/repositories/api_address_repository.dart';
import 'package:cleany/features/booking/presentation/providers/booking_providers.dart';
import 'package:cleany/features/catalog/data/datasources/catalog_remote_data_source.dart';
import 'package:cleany/features/catalog/data/repositories/api_catalog_repository.dart';
import 'package:cleany/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// D1 (QA, 15 Nov): offline cold start, then reconnect. The device says
/// "online" a moment before requests go through, so the one retry at that
/// instant failed again: the Shop tab stayed hidden (dashboard config)
/// and the address chip said "Add a new address" until a pull.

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

/// Requests go through only once [up].
bool up = false;

class _Addresses implements AddressRemoteDataSource {
  @override
  Future<List<Map<String, dynamic>>> list() async {
    if (!up) throw const NoInternetException();
    return [
      {
        'id': 'a1',
        'kind': 'home',
        'area': 'al_sadd',
        'zone': '38',
        'street': '850',
        'building': '12',
        'isDefault': true,
      },
    ];
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Catalog implements CatalogRemoteDataSource {
  @override
  Future<Json> catalog() async {
    if (!up) throw const NoInternetException();
    return {
      'categories': [
        {'key': 'residential_cleaning'},
      ],
    };
  }

  @override
  Future<Json> appConfig() async {
    if (!up) throw const NoInternetException();
    return {
      'shop': {'enabled': true, 'homeBanner': true},
    };
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  late _Net net;

  Future<ProviderContainer> pump(WidgetTester t) async {
    up = false;
    net = _Net();
    final container = ProviderContainer(
      observers: [LoadedProviders.instance],
      retry: noAutoRetry,
      overrides: [
        connectivityServiceProvider.overrideWithValue(net),
        // The real repository: offline, `/app/config` fails and it answers
        // a stand-in with the Shop off (D1, device check of 8133a06).
        catalogRepositoryProvider.overrideWithValue(
          ApiCatalogRepository(_Catalog()),
        ),
        addressRepositoryProvider.overrideWith((ref) {
          final repo = ApiAddressRepository(
            _Addresses(),
            customerId: () => 'u1',
          );
          ref.onDispose(repo.dispose);
          return repo;
        }),
      ],
    );
    addTearDown(container.dispose);
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const ConnectivityRecovery(child: SizedBox()),
      ),
    );
    // What Home reads: the Shop switch and the address chip.
    container.listen(shopEnabledProvider, (_, _) {});
    container.read(addressRepositoryProvider).list();
    await t.pump(const Duration(milliseconds: 200));
    expect(container.read(shopEnabledProvider), isFalse);
    expect(container.read(dashboardConfigProvider).value?.degraded, isTrue);
    expect(container.read(addressRepositoryProvider).loadError, isNotNull);
    return container;
  }

  Future<void> wait(WidgetTester t, Duration d) async {
    for (var i = 0; i < d.inMilliseconds ~/ 100; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  void expectLoaded(ProviderContainer c) {
    expect(c.read(shopEnabledProvider), isTrue);
    expect(c.read(dashboardConfigProvider).value?.degraded, isFalse);
    final repo = c.read(addressRepositoryProvider);
    expect(repo.loadError, isNull);
    expect(repo.list().map((a) => a.id), ['a1']);
  }

  testWidgets('reconnect before requests go through: loads a moment later', (
    t,
  ) async {
    final c = await pump(t);
    net.set(true); // The retry at this instant fails again.
    await wait(t, const Duration(milliseconds: 300));
    expect(c.read(shopEnabledProvider), isFalse);
    up = true; // The network is really up now.
    await wait(t, const Duration(seconds: 7));
    expectLoaded(c);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('offline again: the pending retries stop', (t) async {
    final c = await pump(t);
    net.set(true);
    await wait(t, const Duration(milliseconds: 300));
    net.set(false);
    up = true;
    // Offline again: the pending retries stop.
    await wait(t, const Duration(seconds: 7));
    expect(c.read(shopEnabledProvider), isFalse);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('app resume retries what failed', (t) async {
    final c = await pump(t);
    // The network came back with no event (the app was in the background).
    net.online = true;
    up = true;
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await t.pump();
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await wait(t, const Duration(milliseconds: 500));
    expectLoaded(c);
    await t.pumpWidget(const SizedBox());
  });
}
