import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/booking/data/repositories/api_address_repository.dart';
import '../../features/booking/domain/repositories/booking_repository.dart';
import '../../features/booking/presentation/providers/booking_providers.dart';
import 'offline_recovery.dart';
import '../../features/bookings/presentation/providers/bookings_list_providers.dart';
import '../../features/profile/presentation/providers/account_providers.dart';
import '../../features/shop/presentation/providers/shop_providers.dart';
import '../../features/shop/presentation/viewmodels/shop_store.dart';

/// Pull-to-refresh reloads for data kept in a repository's own memory
/// (re-reading the provider alone would give the same list back).

ProviderContainer _c(BuildContext context) =>
    ProviderScope.containerOf(context, listen: false);

/// The member's bookings (`GET /bookings` and each one's detail), then the
/// Bookings tabs.
Future<void> refreshBookings(BuildContext context) async {
  final c = _c(context);
  // Offline: say so; otherwise what failed (the catalogue, the
  // repository) loads again too.
  if (!await pullOnline(context)) return;
  final BookingRepository repo;
  try {
    repo = await c.read(bookingRepositoryProvider.future);
  } catch (_) {
    return;
  }
  await repo.refresh();
  for (final tab in const ['upcoming', 'active', 'past']) {
    c.invalidate(bookingsTabProvider(tab));
  }
}

/// The Shop: catalogue, cart, delivery and orders.
Future<void> refreshShop(BuildContext context) async {
  final c = _c(context);
  if (!await pullOnline(context)) return;
  await c.read(shopStoreProvider.notifier).refresh();
  c.invalidate(olderShopOrdersProvider);
}

/// The shop list (`GET /shop/stores`) and the basket and orders under it.
Future<void> refreshShopStores(BuildContext context) async {
  final c = _c(context);
  if (!await pullOnline(context)) return;
  c
    ..invalidate(shopMartProvider)
    ..invalidate(shopStoresProvider);
  await (
    c.read(shopStoresProvider.future).then((_) {}, onError: (_) {}),
    c.read(shopStoreProvider.notifier).refresh(),
  ).wait;
  c.invalidate(olderShopOrdersProvider);
}

/// Saved addresses (`GET /addresses`).
Future<void> refreshAddresses(BuildContext context) async {
  final c = _c(context);
  final repo = c.read(addressRepositoryProvider);
  if (repo is ApiAddressRepository) await repo.refresh();
  c
    ..invalidate(savedAddressesProvider)
    ..invalidate(shopAddressesProvider);
}
