import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/api_mode_provider.dart';
import '../../../../app/providers/app_providers.dart';
import '../../../../app/providers/auth_session_provider.dart';
import '../../../../app/providers/locale_provider.dart';
import '../../../auth/presentation/viewmodels/current_user_viewmodel.dart';
import '../../../booking/presentation/providers/booking_providers.dart';
import '../../../booking/presentation/providers/booking_seams.dart';
import '../../data/datasources/shop_remote_data_source.dart';
import '../../data/repositories/api_shop_repository.dart';
import '../../data/repositories/sample_shop_repository.dart';
import '../../domain/entities/shop_entities.dart';
import '../../domain/repositories/shop_repository.dart';
import '../../domain/usecases/shop_usecases.dart';

// --- Seams for the features that aren't built yet (round 3). ---------------

/// The customer's next visit, for "With your next Cleany visit": the
/// nearest booking by Cleany's own team, or null when there is none.
/// The repository still applies the rules (confirmed, 3 h away, within 7
/// days). Round 3: read it from the bookings.
final shopNextVisitProvider = FutureProvider<ShopVisit?>(
  (ref) async => nextShopVisit(
    ref.watch(bookingDataProvider),
    ref.read(bookingClockProvider)(),
  ),
);

/// The bookings an order coming with a visit depends on, by id, so the
/// order can follow the visit (`in_progress` → with the team, `completed`
/// → delivered, cancelled → moved to the next delivery). Null until the
/// bookings exist: those orders then stay packed.
final shopVisitLookupProvider = Provider<ShopVisitLookup?>(
  (ref) => (id) {
    final b = ref.read(bookingDataProvider)?.repo.get(id);
    return b == null ? null : toShopVisit(b);
  },
);

/// The customer's saved addresses, newest default first. Round 3: read
/// them from the addresses feature; adding one on `/address-form` should
/// invalidate this.
final shopAddressesProvider = FutureProvider<List<ShopAddress>>((ref) async {
  final signedIn = await ref.watch(authSessionProvider.future);
  if (!signedIn) return const [];
  final list = await ref.watch(bookingAddressesProvider.future);
  return [for (final a in list) toShopAddress(a)];
});

/// Who the cart and orders belong to: null for a guest.
final shopCustomerIdProvider = FutureProvider<String?>((ref) async {
  final signedIn = await ref.watch(authSessionProvider.future);
  if (!signedIn) return null;
  try {
    final user = await ref.watch(currentUserProvider.future);
    return user == null ? null : 'u_${user.id}';
  } catch (_) {
    return 'u_me';
  }
});

// --- Layers. ---------------------------------------------------------------

/// The API's Shop (`/shop/*`), or the prototype's sample (`SAMPLE_DATA`).
final shopRepositoryProvider = Provider<ShopRepository>((ref) {
  if (ref.watch(useApiProvider)) {
    final repo = ApiShopRepository(
      ShopRemoteDataSource(ref.watch(dioClientProvider)),
      // Read per call: watching it made a new repository (and a full
      // Shop reload, every order's details again) on each bookings read.
      visitLookup: (id) => ref.read(shopVisitLookupProvider)?.call(id),
      // Read per call, as the requests' header is (QA D9).
      language: () =>
          ref.read(localeProvider)?.languageCode ??
          PlatformDispatcher.instance.locale.languageCode,
    );
    ref.onDispose(repo.dispose);
    return repo;
  }
  return SampleShopRepository(
    nextVisit: () => ref.read(shopNextVisitProvider).value,
    visitLookup: ref.watch(shopVisitLookupProvider),
  );
});

/// The shops (`GET /shop/stores`): empty or one while the API has one
/// shop. Kept for the session; pull to refresh reads it again.
/// Cleany Mart (`GET /shop/mart`) for the delivery address: the Shop
/// page in one read. Null: the server has no Mart.
final shopMartProvider = FutureProvider<ShopMart?>((ref) async {
  try {
    await ref.watch(shopAddressesProvider.future);
  } catch (_) {
    // No addresses (offline, signed out): the server's default.
  }
  // Only a different address reloads (the list is read again at start).
  ref.watch(shopDeliveryAddressProvider.select((a) => a?.id));
  final address = ref.read(shopDeliveryAddressProvider);
  final r = await ref.watch(shopRepositoryProvider).mart(address: address);
  return r.when(success: (m) => m, error: (e) => throw e);
});

/// The stores for a set of filters (`GET /shop/stores?filter=`, C176):
/// [keys] the filter keys joined by commas, in order.
final shopFilteredStoresProvider = FutureProvider.autoDispose
    .family<StoresPage, String>((ref, keys) async {
      // Only a different address reloads (the list is read again at start).
      ref.watch(shopDeliveryAddressProvider.select((a) => a?.id));
      final address = ref.read(shopDeliveryAddressProvider);
      final r = await ref
          .watch(shopRepositoryProvider)
          .storesPage(
            address: address,
            filters: keys.isEmpty ? const [] : keys.split(','),
            pageSize: 50,
          );
      return r.when(success: (x) => x, error: (e) => throw e);
    });

final shopStoresProvider = FutureProvider<List<Storefront>>((ref) async {
  // The Mart's shops: Cleany's own (featured) and every other one.
  final mart = await ref.watch(shopMartProvider.future);
  if (mart != null) return [?mart.featured, ...mart.stores];
  // The branches that deliver to the chosen address.
  try {
    await ref.watch(shopAddressesProvider.future);
  } catch (_) {
    // No addresses (offline, signed out): the server's default branches.
  }
  // Only a different address reloads (the list is read again at start).
  ref.watch(shopDeliveryAddressProvider.select((a) => a?.id));
  final address = ref.read(shopDeliveryAddressProvider);
  final r = await ref.watch(shopRepositoryProvider).stores(address: address);
  return r.when(success: (s) => s, error: (e) => throw e);
});

/// The address the Shop delivers to: the one picked on the Shop page,
/// else the default saved one; null for a guest or none saved.
class ShopDeliveryAddress extends Notifier<ShopAddress?> {
  ShopAddress? _picked;

  @override
  ShopAddress? build() {
    final list = ref.watch(shopAddressesProvider).value ?? const [];
    final picked = _picked;
    if (picked != null && list.any((a) => a.id == picked.id)) return picked;
    for (final a in list) {
      if (a.isDefault) return a;
    }
    return list.isEmpty ? null : list.first;
  }

  void pick(ShopAddress a) {
    _picked = a;
    state = a;
  }
}

final shopDeliveryAddressProvider =
    NotifierProvider<ShopDeliveryAddress, ShopAddress?>(
      ShopDeliveryAddress.new,
    );

/// The Cleany Mart pages (the shop list, the shop pages, `store` on each
/// call) whenever the server has a shop to list (owner, 26 Nov: the new
/// page always, even with Cleany's shop alone). False while the list
/// loads, on an error and with none.
final shopMultiStoreProvider = Provider<bool>(
  (ref) => (ref.watch(shopStoresProvider).value?.length ?? 0) >= 1,
);

/// The shop pages open, bottom to top: the top one is the shop the Shop's
/// pages read. Each shop page enters on open and leaves when it closes,
/// so going back lands on the right shop again.
class ShopStoreStack extends Notifier<List<String>> {
  @override
  List<String> build() => const [];

  void enter(String id) {
    if (ref.mounted) state = [...state, id];
  }

  void leave(String id) {
    // The app (or a test) may be gone by the time a page closes.
    if (!ref.mounted) return;
    final i = state.lastIndexOf(id);
    if (i < 0) return;
    state = [...state]..removeAt(i);
  }
}

final shopStoreStackProvider = NotifierProvider<ShopStoreStack, List<String>>(
  ShopStoreStack.new,
);

/// The shop the catalogue is read for: null with one shop, and on the
/// shop list.
final shopCurrentStoreProvider = Provider<String?>((ref) {
  if (!ref.watch(shopMultiStoreProvider)) return null;
  final stack = ref.watch(shopStoreStackProvider);
  return stack.isEmpty ? null : stack.last;
});

/// A shop's card by id, from [shopStoresProvider].
final shopStorefrontProvider = Provider.family<Storefront?, String?>((ref, id) {
  if (id == null) return null;
  for (final s in ref.watch(shopStoresProvider).value ?? const []) {
    if (s.id == id) return s;
  }
  return null;
});

/// The catalogue on its own, for the app-wide Search (no cart, no orders).
final shopCatalogProvider = FutureProvider<ShopCatalog>((ref) async {
  final r = await ref.watch(shopRepositoryProvider).catalog();
  return r.when(success: (c) => c, error: (e) => throw e);
});

/// One category's products, read from the server when the category opens
/// (`GET /shop?category=`), so it shows the current stock and prices.
final shopCategoryProductsProvider = FutureProvider.autoDispose
    .family<List<ShopProduct>, String>((ref, category) async {
      ref.watch(shopCurrentStoreProvider);
      final r = await ref
          .watch(shopRepositoryProvider)
          .categoryProducts(category);
      return r.when(success: (p) => p, error: (e) => throw e);
    });

/// One category of the open store in a [sort] order (screen 3).
final shopSortedProductsProvider = FutureProvider.autoDispose
    .family<List<ShopProduct>, ({String category, String sort})>((
      ref,
      k,
    ) async {
      ref.watch(shopCurrentStoreProvider);
      final r = await ref
          .watch(shopRepositoryProvider)
          .categoryProducts(k.category, sort: k.sort);
      return r.when(success: (p) => p, error: (e) => throw e);
    });

/// One product with its description and how to use (the catalogue's rows
/// have neither against the API).
final shopProductProvider = FutureProvider.autoDispose
    .family<ShopProduct, String>((ref, id) async {
      final r = await ref.watch(shopRepositoryProvider).product(id);
      return r.when(success: (p) => p, error: (e) => throw e);
    });

final setCartQtyUseCaseProvider = Provider(
  (ref) => SetCartQtyUseCase(ref.watch(shopRepositoryProvider)),
);
final addToCartUseCaseProvider = Provider(
  (ref) => AddToCartUseCase(ref.watch(shopRepositoryProvider)),
);
final placeOrderUseCaseProvider = Provider(
  (ref) => PlaceOrderUseCase(ref.watch(shopRepositoryProvider)),
);
final cancelOrderUseCaseProvider = Provider(
  (ref) => CancelOrderUseCase(ref.watch(shopRepositoryProvider)),
);
final buyAgainUseCaseProvider = Provider(
  (ref) => BuyAgainUseCase(ref.watch(shopRepositoryProvider)),
);

/// Order events (`notify`): the banner on the Shop tab, and later the bell.
final shopOrderEventsProvider = StreamProvider<ShopOrderEvent>(
  (ref) => ref.watch(shopRepositoryProvider).events,
);
