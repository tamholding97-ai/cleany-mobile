import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/auth_session_provider.dart';
import '../../../auth/presentation/viewmodels/current_user_viewmodel.dart';
import '../../../booking/presentation/providers/booking_providers.dart';
import '../../../booking/presentation/providers/booking_seams.dart';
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

/// Sample data only: the planned `api/shop.php` doesn't exist yet.
final shopRepositoryProvider = Provider<ShopRepository>(
  (ref) => SampleShopRepository(
    nextVisit: () => ref.read(shopNextVisitProvider).value,
    visitLookup: ref.watch(shopVisitLookupProvider),
  ),
);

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
